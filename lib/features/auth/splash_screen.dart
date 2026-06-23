import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();

    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    try {
      final user = FirebaseAuth.instance.currentUser;
      final prefs = await SharedPreferences.getInstance();

      // 1. Completely fresh install — no language chosen yet
      final String? savedLanguage = prefs.getString('user_language');
      if (savedLanguage == null) {
        context.go('/language');
        return;
      }

      // 2. Not authenticated — go to role/login screen
      if (user == null) {
        context.go('/role');
        return;
      }

      // 3. Authenticated — determine role
      String? role = prefs.getString('user_role');
      if (role == null) {
        role = 'resident';
        await prefs.setString('user_role', 'resident');
      }

      // 4. Route based on role, checking setup completion for each
      if (role == 'worker') {
        final String? ward = prefs.getString('user_ward');
        if (ward == null || ward == 'Not Assigned') {
          context.go('/worker-setup');
        } else {
          context.go('/worker-home');
        }
      } else {
        // FIXED FOR RESIDENT: Directly determines dashboard entry points 
        // strictly on application startup cycle only.
        final bool setupDone = prefs.getBool('setup_done') ?? false;
        if (!setupDone) {
          context.go('/setup');
        } else {
          context.go('/home');
        }
      }
    } catch (e) {
      debugPrint("Auth verification routing exception: $e");
      context.go('/language');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B4332),
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.recycling,
                  size: 56,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'WasteWise',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Smart Waste Management',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.65),
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 64),
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}