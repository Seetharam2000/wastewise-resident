import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';

class JobsScreen extends StatelessWidget {
  const JobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        title: const Text('ഇന്നത്തെ ജോലികൾ',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            onPressed: () => context.go('/earnings'),
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('pickup_requests')
            .where('status', isEqualTo: 'pending')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.check_circle_outline, size: 64, color: Colors.grey),
                SizedBox(height: 12),
                Text('ഇന്ന് ജോലികളൊന്നുമില്ല',
                    style: TextStyle(color: Colors.grey, fontSize: 16)),
              ]),
            );
          }
          final jobs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: jobs.length,
            itemBuilder: (context, index) {
              final job = jobs[index].data() as Map<String, dynamic>;
              final jobId = jobs[index].id;
              final isOnDemand = job['type'] == 'ondemand';
              return GestureDetector(
                onTap: () => context.go('/detail/$jobId'),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isOnDemand
                          ? const Color(0xFFE65100)
                          : const Color(0xFF1B5E20),
                      width: 1.5,
                    ),
                  ),
                  child: Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isOnDemand
                            ? const Color(0xFFFFF3E0)
                            : const Color(0xFFF1F8E9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isOnDemand ? Icons.flash_on : Icons.calendar_today,
                        color: isOnDemand
                            ? const Color(0xFFE65100)
                            : const Color(0xFF1B5E20),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(job['ward'] ?? 'Ward',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 3),
                        Text(
                          isOnDemand ? 'തൽക്ഷണ ശേഖരണം' : 'നിർദ്ദിഷ്ട ശേഖരണം',
                          style: TextStyle(
                            color: isOnDemand
                                ? const Color(0xFFE65100)
                                : Colors.grey[600],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    )),
                    Text('₹${job['amount']}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF1B5E20))),
                    const SizedBox(width: 6),
                    const Icon(Icons.chevron_right, color: Colors.grey),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}