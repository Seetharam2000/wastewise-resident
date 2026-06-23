import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart'; // IMPORT PERSISTENCE LAYER
import '../../main.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Beautiful Kerala Backwaters Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/image_9a0139.webp',
              fit: BoxFit.cover,
            ),
          ),
          
          // 2. Dynamic Dark Green Brand Tint Overlay for UI Legibility
          Positioned.fill(
            child: Container(
              color: const Color(0xFF1B5E20).withValues(alpha: 0.65), 
            ),
          ),

          // 3. Central Interactive Layout Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  
                  // App Branding Header Block
                  Column(
                    children: [
                      const Text(
                        'WasteWise',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w900, 
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Select Your Preferred Language\nഭാഷ തിരഞ്ഞെടുക്കുക',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.70), 
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Option A: English Selection Tile
                  _buildLanguageCard(
                    context: context,
                    title: 'English',
                    subtitle: 'Proceed in English',
                    locale: const Locale('en', 'US'),
                    languageKey: 'en',
                  ),

                  const SizedBox(height: 16),

                  // Option B: Malayalam Selection Tile
                  _buildLanguageCard(
                    context: context,
                    title: 'മലയാളം',
                    subtitle: 'മലയാളത്തിൽ തുടരുക',
                    locale: const Locale('ml', 'IN'),
                    languageKey: 'ml',
                  ),

                  const Spacer(flex: 2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required Locale locale,
    required String languageKey,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            // FIXED: Save the language configuration string key to persistent memory
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('user_language', languageKey);

            if (context.mounted) {
              WasteWiseApp.of(context)?.setLocale(locale); // Correct instance-level call
              context.go('/role');
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B5E20),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 18,
                  color: Color(0xFF1B5E20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}