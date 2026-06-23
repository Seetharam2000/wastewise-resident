import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';

class DetailScreen extends StatefulWidget {
  final String jobId;
  const DetailScreen({super.key, required this.jobId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool _isMarking = false;

  Future<void> _markDone() async {
    setState(() => _isMarking = true);
    await FirebaseFirestore.instance
        .collection('pickup_requests')
        .doc(widget.jobId)
        .update({
      'status': 'completed',
      'completedAt': FieldValue.serverTimestamp(),
      'workerId': 'worker_001',
    });
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ജോലി വിവരങ്ങൾ'),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        leading: BackButton(onPressed: () => context.go('/')),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('pickup_requests')
            .doc(widget.jobId)
            .get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final job = snapshot.data!.data() as Map<String, dynamic>;
          final isOnDemand = job['type'] == 'ondemand';
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF1B5E20), width: 1.5),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(
                      isOnDemand ? Icons.flash_on : Icons.calendar_today,
                      color: isOnDemand
                          ? const Color(0xFFE65100)
                          : const Color(0xFF1B5E20),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isOnDemand ? 'തൽക്ഷണ ശേഖരണം' : 'നിർദ്ദിഷ്ട ശേഖരണം',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ]),
                  const Divider(height: 24),
                  _InfoRow(label: 'വാർഡ്', value: job['ward'] ?? '-'),
                  const SizedBox(height: 8),
                  _InfoRow(label: 'തുക', value: '₹${job['amount']}'),
                  const SizedBox(height: 8),
                  _InfoRow(label: 'നിങ്ങളുടെ വരുമാനം',
                      value: '₹${((job['amount'] as int) * 0.72).round()}',
                      highlight: true),
                ]),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isMarking ? null : _markDone,
                  icon: _isMarking
                      ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.check_circle_outline),
                  label: const Text('ശേഖരണം പൂർത്തിയായി',
                      style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E20),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ]),
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  final bool highlight;
  const _InfoRow({required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(color: Colors.grey)),
      Text(value, style: TextStyle(
        fontWeight: FontWeight.bold,
        color: highlight ? const Color(0xFF1B5E20) : Colors.black,
        fontSize: highlight ? 16 : 14,
      )),
    ]);
  }
}