import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RequestScreen extends StatefulWidget {
  const RequestScreen({super.key});

  @override
  State<RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> {
  String _selectedType = 'scheduled';
  bool _isSubmitting = false;
  bool _submitted = false;

  Future<void> _submitRequest() async {
    setState(() => _isSubmitting = true);
    try {
      await FirebaseFirestore.instance.collection('pickup_requests').add({
        'type': _selectedType,
        'status': 'pending',
        'amount': _selectedType == 'scheduled' ? 40 : 90,
        'createdAt': FieldValue.serverTimestamp(),
        'residentId': 'test_user_001',
        'ward': 'Ward 5, Thrissur',
      });
      setState(() { _submitted = true; _isSubmitting = false; });
    } catch (e) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error submitting request. Try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ശേഖരണം ആവശ്യപ്പെടുക'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        leading: BackButton(onPressed: () => context.go('/')),
      ),
      body: _submitted ? _successView() : _formView(),
    );
  }

  Widget _successView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 80),
          const SizedBox(height: 20),
          const Text('അഭ്യർത്ഥന സ്വീകരിച്ചു!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('നിങ്ങളുടെ ശേഖരണ അഭ്യർത്ഥന രജിസ്റ്റർ ചെയ്തു.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => context.go('/'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            ),
            child: const Text('തിരികെ പോകുക'),
          ),
        ]),
      ),
    );
  }

  Widget _formView() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('ശേഖരണ തരം തിരഞ്ഞെടുക്കുക',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _TypeCard(
          title: 'നിർദ്ദിഷ്ട ശേഖരണം',
          subtitle: 'ആഴ്ചതോറുമുള്ള ഷെഡ്യൂൾ — ₹40',
          icon: Icons.calendar_today,
          selected: _selectedType == 'scheduled',
          onTap: () => setState(() => _selectedType = 'scheduled'),
        ),
        const SizedBox(height: 10),
        _TypeCard(
          title: 'തൽക്ഷണ ശേഖരണം',
          subtitle: 'ഇന്ന് / നാളെ ശേഖരണം — ₹90',
          icon: Icons.flash_on,
          selected: _selectedType == 'ondemand',
          onTap: () => setState(() => _selectedType = 'ondemand'),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F8E9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('മൊത്തം തുക',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text('₹${_selectedType == 'scheduled' ? 40 : 90}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32))),
            ],
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : _submitRequest,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _isSubmitting
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('അഭ്യർത്ഥന സമർപ്പിക്കുക',
                    style: TextStyle(fontSize: 16)),
          ),
        ),
        const SizedBox(height: 16),
      ]),
    );
  }
}

class _TypeCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TypeCard({required this.title, required this.subtitle,
      required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE3F2FD) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xFF1565C0) : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(children: [
          Icon(icon, color: selected ? const Color(0xFF1565C0) : Colors.grey, size: 28),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(
                fontWeight: FontWeight.bold,
                color: selected ? const Color(0xFF1565C0) : Colors.black)),
            Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ])),
          if (selected) const Icon(Icons.check_circle, color: Color(0xFF1565C0)),
        ]),
      ),
    );
  }
}