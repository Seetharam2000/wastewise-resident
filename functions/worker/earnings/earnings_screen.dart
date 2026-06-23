import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('എന്റെ വരുമാനം'),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        leading: BackButton(onPressed: () => context.go('/')),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('pickup_requests')
            .where('status', isEqualTo: 'completed')
            .where('workerId', isEqualTo: 'worker_001')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final jobs = snapshot.data!.docs;
          final total = jobs.fold<int>(0, (sum, doc) {
            final data = doc.data() as Map<String, dynamic>;
            return sum + ((data['amount'] as int? ?? 0) * 72 ~/ 100);
          });
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B5E20),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(children: [
                  const Text('ആകെ വരുമാനം',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 8),
                  Text('₹$total',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 40,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('${jobs.length} ജോലികൾ പൂർത്തിയായി',
                      style: const TextStyle(color: Colors.white60, fontSize: 13)),
                ]),
              ),
              const SizedBox(height: 20),
              const Text('പൂർത്തിയായ ജോലികൾ',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 10),
              Expanded(
                child: jobs.isEmpty
                    ? const Center(child: Text('ഇതുവരെ ജോലികളൊന്നും പൂർത്തിയായിട്ടില്ല',
                        style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        itemCount: jobs.length,
                        itemBuilder: (context, index) {
                          final job = jobs[index].data() as Map<String, dynamic>;
                          final earned = (job['amount'] as int? ?? 0) * 72 ~/ 100;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(children: [
                              const Icon(Icons.check_circle,
                                  color: Color(0xFF1B5E20)),
                              const SizedBox(width: 12),
                              Expanded(child: Text(job['ward'] ?? 'Ward',
                                  style: const TextStyle(fontWeight: FontWeight.w500))),
                              Text('₹$earned',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1B5E20))),
                            ]),
                          );
                        },
                      ),
              ),
            ]),
          );
        },
      ),
    );
  }
}