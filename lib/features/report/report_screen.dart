import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // FIX: Added import to trace real active resident contexts
import '../../l10n/app_localizations.dart';
import '../../core/language_toggle.dart';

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

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submitReport(AppLocalizations l) async {
    if (_descController.text.trim().isEmpty) {
      final errorMsg = (l.description.isNotEmpty) 
          ? l.description 
          : 'Please enter a description';
          
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg)));
      return;
    }
    
    setState(() => _isSubmitting = true);
    try {
      // FIX: Retrieve the active logged-in resident profile context
      final User? currentUser = FirebaseAuth.instance.currentUser;

      await FirebaseFirestore.instance.collection('grievances').add({
        'issueType': _selectedIssue,
        'description': _descController.text.trim(),
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
        'residentId': currentUser?.uid ?? 'anonymous_resident', // FIX: Injects actual Firebase Auth User ID
        'ward': 'Ward 5, Thrissur',
      });
      
      if (!mounted) return;
      setState(() { _submitted = true; _isSubmitting = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error saving grievance. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    
    if (l == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFFC62828),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text((l.reportTitle.isNotEmpty) ? l.reportTitle : 'Report Issue'),
        backgroundColor: const Color(0xFFC62828),
        foregroundColor: Colors.white,
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: LanguageToggle(),
          ),
        ],
      ),
      body: _submitted ? _successView(l) : _formView(l),
    );
  }

  Widget _successView(AppLocalizations l) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, 
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 80),
            const SizedBox(height: 20),
            Text(
              (l.reportSuccess.isNotEmpty) ? l.reportSuccess : 'Report Submitted',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              (l.reportSuccessMsg.isNotEmpty) ? l.reportSuccessMsg : 'Thank you. Your complaint is tracked under review.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/home');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              ),
              child: Text((l.goBack.isNotEmpty) ? l.goBack : 'Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _formView(AppLocalizations l) {
    final issueTypes = [
      {
        'id': 'missed_pickup', 
        'label': (l.missedPickup.isNotEmpty) ? l.missedPickup : 'Missed Pickup'
      },
      {
        'id': 'late_pickup', 
        'label': (l.latePickup.isNotEmpty) ? l.latePickup : 'Late Pickup'
      },
      {
        'id': 'worker_issue', 
        'label': (l.workerIssue.isNotEmpty) ? l.workerIssue : 'Worker Issue'
      },
      {
        'id': 'other', 
        'label': (l.other.isNotEmpty) ? l.other : 'Other'
      },
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    (l.selectIssue.isNotEmpty) ? l.selectIssue : 'Select Issue Type',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: issueTypes.map((issue) {
                      final selected = _selectedIssue == issue['id'];
                      return GestureDetector(
                        onTap: () => setState(() => _selectedIssue = issue['id'] as String),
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
                          child: Text(
                            issue['label'] ?? '', 
                            style: TextStyle(
                              color: selected ? const Color(0xFFC62828) : Colors.black87,
                              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    (l.description.isNotEmpty) ? l.description : 'Description',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _descController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: (l.descHint.isNotEmpty) ? l.descHint : 'Provide context details here...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFC62828), width: 2),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : () => _submitReport(l),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFC62828),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : Text(
                                (l.submitReport.isNotEmpty) ? l.submitReport : 'Submit Report',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}