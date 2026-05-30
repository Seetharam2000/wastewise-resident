import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'firebase_options.dart';
import 'features/jobs/jobs_screen.dart';
import 'features/job_detail/detail_screen.dart';
import 'features/earnings/earnings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const WorkerApp());
}

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const JobsScreen()),
    GoRoute(path: '/detail/:id', builder: (context, state) =>
        DetailScreen(jobId: state.pathParameters['id']!)),
    GoRoute(path: '/earnings', builder: (context, state) => const EarningsScreen()),
  ],
);

class WorkerApp extends StatelessWidget {
  const WorkerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'WasteWise Worker',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
        useMaterial3: true,
      ),
    );
  }
}