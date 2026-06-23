import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';

// Firebase configuration keys
import 'firebase_options.dart'; 

// Localization asset fallback stub
import 'l10n/app_localizations.dart';

// Auth & Onboarding Screen Imports
import 'features/auth/splash_screen.dart';
import 'features/auth/language_selection_screen.dart';
import 'features/auth/role_screen.dart';             
import 'features/auth/otp_screen.dart';              

// Feature Screen Imports
import 'features/home/home_screen.dart';
import 'features/request/request_screen.dart';
import 'features/report/report_screen.dart';
import 'features/manual/user_manual_screen.dart'; 
import 'features/rewards/rewards_screen.dart'; 
import 'features/rewards/payment_screen.dart'; 

// General Ward Setup Screen Import
import 'features/setup/ward_setup_screen.dart'; 

// Tracking Screen Imports
import 'features/tracking/tracking_screen.dart';
import 'features/tracking/vehicle_tracking_screen.dart';

// Worker App Screen Imports
import 'features/worker/worker_home_screen.dart';
import 'features/worker/worker_setup_screen.dart';

// History Screen Import
import 'features/history/resident_history_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase initialization info: $e");
  }
  runApp(const WasteWiseApp());
}

/// Global Routing Matrix combining both app structures
final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    // The entry bridge
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) => const SplashScreen(),
    ),
    
    // ONBOARDING FLOW PATHS
    GoRoute(
      path: '/language',
      builder: (BuildContext context, GoRouterState state) => const LanguageSelectionScreen(),
    ),
    GoRoute(
      path: '/role', 
      builder: (BuildContext context, GoRouterState state) => const RoleScreen(),
    ),
    GoRoute(
      path: '/otp',
      builder: (BuildContext context, GoRouterState state) => const OtpScreen(),
    ),
    GoRoute(
      path: '/setup', 
      builder: (BuildContext context, GoRouterState state) => const WardSetupScreen(),
    ),
    
    // RESIDENT FEATURES ROADMAP (Untouched & Fully Intact)
    GoRoute(
      path: '/home',
      builder: (BuildContext context, GoRouterState state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/request',
      builder: (BuildContext context, GoRouterState state) => const RequestScreen(),
    ),
    GoRoute(
      path: '/report',
      builder: (BuildContext context, GoRouterState state) => const ReportScreen(),
    ),
    GoRoute(
      path: '/manual',
      builder: (BuildContext context, GoRouterState state) => const UserManualScreen(),
    ),
    GoRoute(
      path: '/rewards', 
      builder: (BuildContext context, GoRouterState state) => const RewardsScreen(),
    ),
    GoRoute(
      path: '/payment',
      builder: (BuildContext context, GoRouterState state) {
        final Map<String, dynamic> data = state.extra is Map<String, dynamic>
            ? state.extra as Map<String, dynamic>
            : {'amount': 150.00, 'serviceType': 'Custom Request Pickup'};
            
        return PaymentScreen(paymentData: data);
      },
    ),
    GoRoute(
      path: '/tracking',
      builder: (BuildContext context, GoRouterState state) => const TrackingScreen(),
    ),
    GoRoute(
      path: '/vehicle-tracking',
      builder: (BuildContext context, GoRouterState state) => const VehicleTrackingScreen(),
    ),
    GoRoute(
      path: '/history',
      builder: (BuildContext context, GoRouterState state) => const ResidentHistoryScreen(),
    ),

    // WORKER FEATURES ROADMAP
    GoRoute(
      path: '/worker-home',
      builder: (BuildContext context, GoRouterState state) => const WorkerHomeScreen(),
    ),
    GoRoute(
      path: '/worker-setup',
      builder: (BuildContext context, GoRouterState state) => const WorkerSetupScreen(),
    ),
    
    // FIXED: Added missing worker paths to resolve GoExceptions safely
    GoRoute(
      path: '/jobs',
      builder: (BuildContext context, GoRouterState state) => const ActiveJobsScreen(),
    ),
    GoRoute(
      path: '/worker-completed',
      builder: (BuildContext context, GoRouterState state) => const WorkerCompletedCollectionsScreen(),
    ),
    GoRoute(
      path: '/worker-reviews',
      builder: (BuildContext context, GoRouterState state) => const WorkerReviewsScreen(),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text('Routing error destination: ${state.error}'),
    ),
  ),
);

// =============================================================================
// SANITATION PARTNER SUB-FEATURE VIEWS (MAPPED SAFELY TO AVOID BLANK CRASHES)
// =============================================================================

class ActiveJobsScreen extends StatelessWidget {
  const ActiveJobsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Collection Jobs', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF1B4332),
        leading: BackButton(onPressed: () => context.go('/worker-home')),
      ),
      body: const Center(child: Text('No active collection requests available inside your registered ward.')),
    );
  }
}

class WorkerCompletedCollectionsScreen extends StatelessWidget {
  const WorkerCompletedCollectionsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Completed Collections Log', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF1B4332),
        leading: BackButton(onPressed: () => context.go('/worker-home')),
      ),
      body: const Center(child: Text('Historical closed collection entries will appear here.')),
    );
  }
}

class WorkerReviewsScreen extends StatelessWidget {
  const WorkerReviewsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resident Feedback & Reviews', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF1B4332),
        leading: BackButton(onPressed: () => context.go('/worker-home')),
      ),
      body: const Center(child: Text('Community operational rating scores and reviews metric panel.')),
    );
  }
}

// =============================================================================
// MAIN APP SHELL CONFIGURATION ENTRYPOINT
// =============================================================================

class WasteWiseApp extends StatefulWidget {
  const WasteWiseApp({super.key});

  @override
  State<WasteWiseApp> createState() => WasteWiseAppState();

  static WasteWiseAppState? of(BuildContext context) {
    return context.findAncestorStateOfType<WasteWiseAppState>();
  }
}

class WasteWiseAppState extends State<WasteWiseApp> {
  Locale? _locale;

  void setLocale(Locale value) {
    setState(() {
      _locale = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'WasteWise',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('ml', 'IN'),
      ],
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFF1B4332),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B4332),
          primary: const Color(0xFF1B4332),
        ),
      ),
    );
  }
}