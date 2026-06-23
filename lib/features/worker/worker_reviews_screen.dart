import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WorkerReviewsScreen extends StatelessWidget {
  const WorkerReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Reviews'),
        backgroundColor: const Color(0xFF1B4332),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/worker-home'),
        ),
      ),
      body: const Center(
        child: Text('Resident reviews and ratings will be listed here.'),
      ),
    );
  }
}