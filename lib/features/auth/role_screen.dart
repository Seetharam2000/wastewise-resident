import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/language_toggle.dart';

class RoleScreen extends StatelessWidget {
  const RoleScreen({super.key});

  // Saves the chosen role to SharedPreferences then navigates to OTP.
  // Extracted as a static helper so both cards can call it without
  // converting the whole widget to StatefulWidget.
  static Future<void> _selectRole(BuildContext context, String role) async {
    final prefs = await SharedPreferences.getInstance();
    // FIXED: Key updated to 'user_role' to match the key checked in OtpScreen
    await prefs.setString('user_role', role);
    if (context.mounted) context.go('/otp');
  }

  @override
  Widget build(BuildContext context) {
    final isMl = Localizations.localeOf(context).languageCode == 'ml';

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage('assets/images/background.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withValues(alpha: 0.35),
              BlendMode.darken,
            ),
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // TOP BAR WITH LANGUAGE UTILITY
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [LanguageToggle()],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 16.0),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 700),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 40),

                          // APP BRANDING LOGO
                          Center(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1B4332),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.recycling,
                                color: Colors.white,
                                size: 48,
                              ),
                            ),
                          ),
                          const SizedBox(height: 48),

                          // HEADER
                          Text(
                            isMl ? 'ആരാണ് നിങ്ങൾ?' : 'Who are you?',
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isMl
                                ? 'തുടരുന്നതിന് നിങ്ങളുടെ റോൾ തിരഞ്ഞെടുക്കുക'
                                : 'Select your role to continue',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: 32),

                          // RESIDENT CARD
                          _RoleSelectionCard(
                            icon: Icons.home_outlined,
                            iconColor: const Color(0xFF1E3A8A),
                            iconBg: const Color(0xFFEFF6FF),
                            title: isMl ? 'റസിഡന്റ്' : 'Resident',
                            subtitle: isMl
                                ? 'ശേഖരണ അഭ്യർത്ഥനകൾ, പരാതികൾ നൽകുക'
                                : 'Request collection, report issues',
                            onTap: () => _selectRole(context, 'resident'),
                          ),
                          const SizedBox(height: 16),

                          // WORKER CARD
                          _RoleSelectionCard(
                            icon: Icons.local_shipping_outlined,
                            iconColor: const Color(0xFF14532D),
                            iconBg: const Color(0xFFF0FDF4),
                            title: isMl ? 'തൊഴിലാളി' : 'Worker',
                            subtitle: isMl
                                ? 'ജоലികൾ പരിശോധിക്കുക, ശേഖരണം പൂർത്തിയാക്കുക'
                                : 'View jobs, complete collections',
                            onTap: () => _selectRole(context, 'worker'),
                          ),
                          const SizedBox(height: 60),

                          // FOOTER
                          Center(
                            child: Text(
                              'WasteWise — Kerala Waste Collection System',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── ROLE SELECTION CARD ───────────────────────────────────────────────────────
class _RoleSelectionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _RoleSelectionCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Color(0xFF9CA3AF),
              ),
            ],
          ),
        ),
      ),
    );
  }
}