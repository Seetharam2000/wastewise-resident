import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class ResidentHistoryScreen extends StatelessWidget {
  const ResidentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        appBar: AppBar(
          title: const Text('My History Logs', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.local_shipping), text: 'Pickups'),
              Tab(icon: Icon(Icons.gavel), text: 'Grievances'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _PickupsHistoryList(),
            _ReportsHistoryList(),
          ],
        ),
      ),
    );
  }
}

/// 1. PICKUPS HISTORY TAB LAYOUT
class _PickupsHistoryList extends StatelessWidget {
  const _PickupsHistoryList();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final String currentUserId = user?.uid ?? 'test_user_001';

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('pickup_requests')
          .where('residentId', isEqualTo: currentUserId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _HistoryHelpers().buildEmptyState(
            Icons.error_outline,
            'Something went wrong loading data.',
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF1565C0)));
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const _HistoryHelpers().buildEmptyState(
            Icons.delete_outline,
            'No pickup requests found yet.',
          );
        }

        // Sort documents locally in memory (Newest first)
        final sortedDocs = List.from(docs);
        sortedDocs.sort((a, b) {
          final aData = a.data() as Map<String, dynamic>;
          final bData = b.data() as Map<String, dynamic>;
          final aDate = aData['createdAt'] ?? aData['completedAt'] ?? '';
          final bDate = bData['createdAt'] ?? bData['completedAt'] ?? '';
          return bDate.toString().compareTo(aDate.toString());
        });

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: sortedDocs.length,
          itemBuilder: (context, index) {
            final data = sortedDocs[index].data() as Map<String, dynamic>;
            
            final type = data['type'] ?? 'scheduled';
            final status = data['status'] ?? 'pending';
            final ward = data['ward'] ?? 'Ward Area';
            final amount = data['amount']?.toString() ?? '0';

            String dateDisplayStr = 'N/A';
            final rawDate = data['createdAt'] ?? data['completedAt'];
            if (rawDate != null) {
              try {
                final parsedDate = DateTime.parse(rawDate.toString());
                dateDisplayStr = DateFormat('EEE, MMM d, yyyy').format(parsedDate);
              } catch (_) {}
            }

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: type == 'ondemand' 
                      ? const Color(0xFFFFE0B2) 
                      : (type == 'demo' ? Colors.purple.shade50 : const Color(0xFFE3F2FD)),
                  child: Icon(
                    Icons.local_shipping,
                    color: type == 'ondemand' 
                        ? const Color(0xFFE65100) 
                        : (type == 'demo' ? Colors.purple.shade700 : const Color(0xFF1565C0)),
                  ),
                ),
                title: Text(
                  type == 'ondemand' 
                      ? 'On-Demand Express' 
                      : (type == 'demo' ? 'Instant Demo Request' : 'Scheduled Pickup'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('Date: $dateDisplayStr\nRegion: $ward (₹$amount)'),
                isThreeLine: true,
                trailing: const _HistoryHelpers().buildStatusTag(status),
              ),
            );
          },
        );
      },
    );
  }
}

/// 2. REPORTS / GRIEVANCES HISTORY TAB LAYOUT
class _ReportsHistoryList extends StatelessWidget {
  const _ReportsHistoryList();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final String currentUserId = user?.uid ?? 'test_user_001';

    return StreamBuilder<QuerySnapshot>(
      // FIXED: Synchronized targeting precisely to the 'reports' database collection index path 
      stream: FirebaseFirestore.instance
          .collection('reports')
          .where('residentId', isEqualTo: currentUserId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _HistoryHelpers().buildEmptyState(
            Icons.error_outline,
            'Something went wrong loading data.',
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF1565C0)));
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          // FIXED: Replaced invalid 'Icons.assignment_turned_in_outline' with a legal framework enum asset
          return const _HistoryHelpers().buildEmptyState(
            Icons.assignment_turned_in,
            'No reported grievances found.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final issueType = data['issueType'] ?? 'other';
            final desc = data['description'] ?? 'No extra details provided';
            final status = data['status'] ?? 'open';

            String readableType = issueType.toString().replaceAll('_', ' ');
            readableType = readableType.isEmpty 
                ? 'Reported Issue' 
                : '${readableType[0].toUpperCase()}${readableType.substring(1)}';

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFEBEE),
                  child: Icon(Icons.report_problem, color: Color(0xFFC62828)),
                ),
                title: Text(
                  readableType,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  desc,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const _HistoryHelpers().buildStatusTag(status),
              ),
            );
          },
        );
      },
    );
  }
}

/// Helper container class providing component layout generation styles
class _HistoryHelpers {
  const _HistoryHelpers();

  Widget buildEmptyState(IconData icon, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildStatusTag(String status) {
    Color badgeColor;
    Color textColor;
    String label = status.toLowerCase();

    if (label == 'completed' || label == 'resolved') {
      badgeColor = const Color(0xFFE8F5E9);
      textColor = const Color(0xFF2E7D32);
    } else if (label == 'pending' || label == 'open' || label == 'unassigned') {
      badgeColor = const Color(0xFFFFF3E0);
      textColor = const Color(0xFFE65100);
    } else if (label == 'in_progress') {
      badgeColor = const Color(0xFFE3F2FD);
      textColor = const Color(0xFF1565C0);
    } else {
      badgeColor = Colors.grey.shade100;
      textColor = Colors.grey.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 11,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}