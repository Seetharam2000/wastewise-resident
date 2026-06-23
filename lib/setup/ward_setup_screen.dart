import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';

class WardSetupScreen extends StatefulWidget {
  const WardSetupScreen({super.key});

  @override
  State<WardSetupScreen> createState() => _WardSetupScreenState();
}

class _WardSetupScreenState extends State<WardSetupScreen> {
  bool _isLocating = false;
  String? _detectedArea;
  String? _selectedWard;
  String? _selectedDistrict;

  final List<String> _districts = [
    'Thiruvananthapuram', 'Kollam', 'Pathanamthitta', 'Alappuzha',
    'Kottayam', 'Idukki', 'Ernakulam', 'Thrissur', 'Palakkad',
    'Malappuram', 'Kozhikode', 'Wayanad', 'Kannur', 'Kasaragod'
  ];

  final Map<String, List<String>> _wardsByDistrict = {
    'Thrissur': ['Ward 1', 'Ward 2', 'Ward 3', 'Ward 4', 'Ward 5', 'Ward 6', 'Ward 7', 'Ward 8', 'Ward 9', 'Ward 10'],
    'Ernakulam': ['Ward 1', 'Ward 2', 'Ward 3', 'Ward 4', 'Ward 5', 'Ward 6', 'Ward 7', 'Ward 8', 'Ward 9', 'Ward 10'],
    'Kozhikode': ['Ward 1', 'Ward 2', 'Ward 3', 'Ward 4', 'Ward 5', 'Ward 6', 'Ward 7', 'Ward 8', 'Ward 9', 'Ward 10'],
    'Thiruvananthapuram': ['Ward 1', 'Ward 2', 'Ward 3', 'Ward 4', 'Ward 5', 'Ward 6', 'Ward 7', 'Ward 8', 'Ward 9', 'Ward 10'],
  };

  Future<void> _detectLocation() async {
    setState(() => _isLocating = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _isLocating = false);
          return;
        }
      }
      final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium);
      final placemarks = await placemarkFromCoordinates(
          position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final area = place.subLocality ?? place.locality ?? '';
        final district = place.administrativeArea ?? '';
        setState(() {
          _detectedArea = '$area, $district, Kerala';
          for (final d in _districts) {
            if (district.toLowerCase().contains(d.toLowerCase()) ||
                d.toLowerCase().contains(district.toLowerCase())) {
              _selectedDistrict = d;
              break;
            }
          }
          _isLocating = false;
        });
      }
    } catch (e) {
      setState(() => _isLocating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not detect location. Please select manually.')));
    }
  }

  // This handles direct routing right into your dashboard layout
  Future<void> _saveAndContinue() async {
    if (_selectedDistrict == null || _selectedWard == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your district and ward')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('district', _selectedDistrict!);
    await prefs.setString('ward', _selectedWard!);
    await prefs.setBool('setup_done', true);

    if (mounted) {
      // FIXED: Navigates straight to dashboard path parameters bypassing any splash screens
      context.go('/home'); 
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMl = Localizations.localeOf(context).languageCode == 'ml';

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              
              // HEADER AREA WITH RAW MINIMALIST LOCATION PIN
              Center(
                child: Column(
                  children: [
                    // FIXED: Removed green container box background wrapper entirely.
                    const Icon(
                      Icons.location_on,
                      color: Color(0xFF2E7D32),
                      size: 72,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isMl ? 'നിങ്ങളുടെ വാർഡ് സജ്ജമാക്കുക' : 'Set up your ward',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isMl
                          ? 'ശരിയായ ശേഖരണ ഷെഡ്യൂൾ ലഭിക്കാൻ നിങ്ങളുടെ സ്ഥാനം നൽകുക'
                          : 'Provide your location to get the right collection schedule',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // GPS Detect Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isLocating ? null : _detectLocation,
                  icon: _isLocating
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.my_location),
                  label: Text(isMl ? 'GPS ഉപയോഗിച്ച് കണ്ടെത്തുക' : 'Detect using GPS'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: Color(0xFF2E7D32), width: 1.5),
                    foregroundColor: const Color(0xFF2E7D32),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),

              // Detected Area Block
              if (_detectedArea != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF2E7D32).withAlpha(76)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(_detectedArea!, style: const TextStyle(color: Color(0xFF2E7D32), fontSize: 13)),
                    ),
                  ]),
                ),
              ],

              const SizedBox(height: 24),
              Text(
                isMl ? 'അല്ലെങ്കിൽ സ്വമേധയാ തിരഞ്ഞെടുക്കുക' : 'Or select manually', 
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13)
              ),
              const SizedBox(height: 12),

              // District Dropdown
              Text(isMl ? 'ജില്ല' : 'District', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    hint: Text(isMl ? 'ജില്ല തിരഞ്ഞെടുക്കുക' : 'Select district'),
                    value: _selectedDistrict,
                    items: _districts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                    onChanged: (val) => setState(() {
                      _selectedDistrict = val;
                      _selectedWard = null;
                    }),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Ward Dropdown
              Text(isMl ? 'വാർഡ്' : 'Ward', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    hint: Text(isMl ? 'വാർഡ് തിരഞ്ഞെടുക്കുക' : 'Select ward'),
                    value: _selectedWard,
                    items: (_selectedDistrict != null
                            ? (_wardsByDistrict[_selectedDistrict] ?? List.generate(10, (i) => 'Ward ${i + 1}'))
                            : <String>[])
                        .map((w) => DropdownMenuItem(value: w, child: Text(w)))
                        .toList(),
                    onChanged: _selectedDistrict == null ? null : (val) => setState(() => _selectedWard = val),
                  ),
                ),
              ),

              const SizedBox(height: 56),

              // FIXED: Removed solid colored ElevatedButton box completely. 
              // Transparent text-link layout with tap gesture interactions.
              Center(
                child: GestureDetector(
                  onTap: _saveAndContinue,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 40),
                      child: Text(
                        isMl ? 'തുടരുക' : 'Continue',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}