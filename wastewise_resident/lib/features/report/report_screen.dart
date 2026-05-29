import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _descController = TextEditingController();
  String _selectedIssue = 'missed_pickup';
  bool _isSubmitting = false;
  bool _submitted = false;

  final List<Map<String, String>> _issueTypes = [
    {'id': 'missed_pickup', 'label': 'ശേഖരണം മിസ്സ് ആയി', 'icon': '🚛'},
    {'id': 'late_pickup',   'label': 'വൈകിയ ശേഖരണം',     'icon': '⏰'},
    {'id': 'worker_issue',  'label': 'തൊഴിലാളി പ്രശ്നം',  'icon': '👷'},
    {'id': 'other',         'label': 'മറ്റുള്ളവ',           'icon': '📝'},
  ];

  Future<void> _submitReport() async {
    if (_descController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('വിവരണം നൽകുക')));
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      await FirebaseFirestore.instance.collection('grievances').add({
        'issueType': _selectedIssue,
        'description': _descController.text.trim(),
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
        'residentId': 'test_user_001',
        'ward': 'Ward 5, Thrissur',
      });
      setState(() { _submitted = true; _isSubmitting = false; });
    } catch (e) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error. Try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('പരാതി റിപ്പോർട്ട്'),
        backgroundColor: const Color(0xFFC62828),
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
          const Text('പരാതി നൽകി!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('നിങ്ങളുടെ പരാതി രജിസ്റ്റർ ചെയ്തു. ഞങ്ങൾ ബന്ധപ്പെടും.',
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
        const Text('പ്രശ്നം തിരഞ്ഞെടുക്കുക',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: _issueTypes.map((issue) {
            final selected = _selectedIssue == issue['id'];
            return GestureDetector(
              onTap: () => setState(() => _selectedIssue = issue['id']!),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFFFFEBEE) : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: selected ? const Color(0xFFC62828) : Colors.grey.shade300,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Text('${issue['icon']} ${issue['label']}',
                    style: TextStyle(
                      color: selected ? const Color(0xFFC62828) : Colors.black87,
                      fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                    )),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        const Text('വിവരണം',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: _descController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'എന്താണ് സംഭവിച്ചതെന്ന് വിശദീകരിക്കുക...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFC62828), width: 2),
            ),
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : _submitReport,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC62828),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _isSubmitting
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('പരാതി സമർപ്പിക്കുക',
                    style: TextStyle(fontSize: 16)),
          ),
        ),
        const SizedBox(height: 16),
      ]),
    );
  }
}