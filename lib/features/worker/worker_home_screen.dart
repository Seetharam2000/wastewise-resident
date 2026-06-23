import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WorkerHomeScreen extends StatefulWidget {
  const WorkerHomeScreen({super.key});

  @override
  State<WorkerHomeScreen> createState() => _WorkerHomeScreenState();
}

class _WorkerHomeScreenState extends State<WorkerHomeScreen> {
  String _assignedWard = 'Loading...';
  int _activeJobsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadWorkerPreference();
  }

  Future<void> _loadWorkerPreference() async {
    final prefs = await SharedPreferences.getInstance();
    
    // KEY ALIGNMENT FIX: Read from 'ward' to match the WorkerSetupScreen key
    final savedWard = prefs.getString('ward') ?? 'Not Assigned';
    
    setState(() {
      _assignedWard = savedWard;
    });

    if (savedWard != 'Not Assigned') {
      FirebaseFirestore.instance
          .collection('requests')
          .where('ward', isEqualTo: savedWard)
          .where('status', isEqualTo: 'pending')
          .snapshots()
          .listen((snapshot) {
        if (mounted) {
          setState(() {
            _activeJobsCount = snapshot.docs.length;
          });
        }
      });
    }
  }

  Future<void> _handleLogout(BuildContext context) async {
    // 1. Sign out from Firebase state
    await FirebaseAuth.instance.signOut();

    // 2. Clear out persistent local storage variables completely
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_role');
    await prefs.remove('ward'); // Clears aligned 'ward' key
    await prefs.remove('is_logged_in');
    await prefs.remove('setup_done');

    // 3. Route cleanly back to language selection
    if (context.mounted) {
      context.go('/language');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      appBar: AppBar(
        title: const Text(
          'Sanitation Partner Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1B4332),
        elevation: 4,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Logout',
            onPressed: () => _handleLogout(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Color(0xFF1B4332),
                        child: Icon(Icons.engineering, color: Colors.white),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Welcome Back, Partner',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.location_on, size: 14, color: Colors.grey),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'Assigned Ward: $_assignedWard',
                                    style: const TextStyle(color: Colors.grey),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Your Operational Tools',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B4332),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    _buildWorkerMenuCard(
                      context: context,
                      title: 'View Active Jobs ($_activeJobsCount)',
                      subtitle: 'Check pending waste collection requests in your ward.',
                      targetRoute: '/jobs',
                    ),
                    const SizedBox(height: 16),
                    _buildWorkerMenuCard(
                      context: context,
                      title: 'Completed Collections',
                      subtitle: 'History of closed collection logs and digital weights.',
                      targetRoute: '/worker-completed',
                    ),
                    const SizedBox(height: 16),
                    _buildWorkerMenuCard(
                      context: context,
                      title: 'Customer Reviews',
                      subtitle: 'Feedback, performance ratings, and community remarks.',
                      targetRoute: '/worker-reviews',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWorkerMenuCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String targetRoute,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        // NAVIGATION FIX: Use push instead of go to preserve dashboard on the backstack
        onTap: () => context.push(targetRoute),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title, 
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle, 
                      style: const TextStyle(fontSize: 13, color: Colors.grey)
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}