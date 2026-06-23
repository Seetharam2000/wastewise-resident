import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WorkerCompletedScreen extends StatelessWidget {
  const WorkerCompletedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Completed Collections'),
        backgroundColor: const Color(0xFF1B4332),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/worker-home'),
        ),
      ),
      body: const Center(
        child: Text('History of completed collections will be listed here.'),
      ),
    );
  }
}