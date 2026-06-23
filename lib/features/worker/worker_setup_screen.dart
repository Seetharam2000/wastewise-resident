import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';

class WorkerSetupScreen extends StatefulWidget {
  const WorkerSetupScreen({super.key});

  @override
  State<WorkerSetupScreen> createState() => _WorkerSetupScreenState();
}

class _WorkerSetupScreenState extends State<WorkerSetupScreen> {
  String? _selectedWard;
  String? _selectedDistrict;

  final List<String> _districts = ['Ernakulam', 'Thrissur', 'Kozhikode', 'Thiruvananthapuram'];
  final List<String> _wards = ['Ward 1', 'Ward 2', 'Ward 3', 'Ward 4', 'Ward 5', 'Ward 6'];

  Future<void> _saveAndContinue() async {
    if (_selectedDistrict == null || _selectedWard == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your district and ward')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    
    // CONNECTIVITY FIX: Format string explicitly to match resident entries exactly: "Ward X, District"
    final String combinedWardValue = '$_selectedWard, $_selectedDistrict';

    await prefs.setString('district', _selectedDistrict!);
    await prefs.setString('ward', combinedWardValue); // Persists: "Ward 5, Thrissur"
    await prefs.setBool('setup_done', true);

    if (mounted) {
      // Direct navigation to the dashboard
      context.go('/worker-home'); 
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              
              const Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: Color(0xFF2E7D32),
                      size: 72,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Set up your ward',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Provide your location to get the right collection schedule',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),
              const Text('Or select manually', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 16),

              // District Dropdown
              const Text('District', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
                    hint: const Text('Select district'),
                    value: _selectedDistrict,
                    items: _districts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                    onChanged: (val) => setState(() {
                      _selectedDistrict = val;
                      _selectedWard = null;
                    }),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Ward Dropdown
              const Text('Ward', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
                    hint: const Text('Select ward'),
                    value: _selectedWard,
                    items: _wards.map((w) => DropdownMenuItem(value: w, child: Text(w))).toList(),
                    onChanged: _selectedDistrict == null ? null : (val) => setState(() => _selectedWard = val),
                  ),
                ),
              ),

              const SizedBox(height: 56),

              Center(
                child: GestureDetector(
                  onTap: _saveAndContinue,
                  child: const MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 40),
                      child: Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}