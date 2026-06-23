import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/language_toggle.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _handleLogout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    if (!context.mounted) return;
    context.go('/language');
  }

  void _showNotificationsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notifications',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.local_shipping, color: Color(0xFF2E7D32)),
                title: const Text('Driver is nearby'),
                subtitle: const Text(
                  'Collection vehicle will arrive at your ward within 15 minutes.',
                ),
                trailing: Text(
                  'Just now',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMl = Localizations.localeOf(context).languageCode == 'ml';

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── TOP BAR ──────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isMl ? "വേസ്റ്റ്വൈസ് ഡാഷ്‌ബോർഡ്" : "WasteWise Dashboard",
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            shadows: [
                              Shadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 2)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isMl ? "വീണ്ടും സ്വാഗതം, റസിഡന്റ്" : "Welcome back, Resident",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.9),
                            shadows: const [
                              Shadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 1)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.notifications_outlined, color: Colors.white, size: 26),
                          tooltip: isMl ? 'അറിയിപ്പുകൾ' : 'Notifications',
                          onPressed: () => _showNotificationsBottomSheet(context),
                        ),
                        const SizedBox(width: 4),
                        const LanguageToggle(),
                        const SizedBox(width: 4),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert, color: Colors.white, size: 26),
                          tooltip: isMl ? 'മെനു' : 'Menu',
                          onSelected: (value) {
                            if (value == 'logout') _handleLogout(context);
                          },
                          itemBuilder: (BuildContext context) => [
                            PopupMenuItem<String>(
                              value: 'logout',
                              child: Row(
                                children: [
                                  Icon(Icons.logout, color: Colors.red.shade700, size: 20),
                                  const SizedBox(width: 12),
                                  Text(
                                    isMl ? 'ലോഗ്ഔട്ട്' : 'Logout',
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── MAIN SCROLL AREA ─────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),

                          // 1. QUICK ACTIONS HEADER
                          _buildSectionHeader(
                            isMl ? "പെട്ടെന്നുള്ള പ്രവർത്തനങ്ങൾ" : "Quick Actions",
                          ),
                          const SizedBox(height: 16),

                          // QUICK ACTIONS GRID
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 1.3,
                            children: [
                              _buildMenuCard(
                                context: context,
                                icon: Icons.local_shipping_outlined,
                                title: isMl ? "ശേഖരണ അഭ്യർത്ഥന" : "Request Collection",
                                route: '/request',
                              ),
                              _buildMenuCard(
                                context: context,
                                icon: Icons.report_problem_outlined,
                                title: isMl ? "പരാതി നൽകുക" : "Report Issue",
                                route: '/report',
                              ),
                              _buildMenuCard(
                                context: context,
                                icon: Icons.location_on_outlined,
                                title: isMl ? "വാഹനം ട്രാക്ക് ചെയ്യുക" : "Track Vehicle",
                                route: '/tracking',
                              ),
                              _buildMenuCard(
                                context: context,
                                icon: Icons.card_giftcard_outlined,
                                title: isMl ? "സമ്മാനങ്ങൾ" : "Rewards",
                                route: '/rewards',
                              ),
                              _buildMenuCard(
                                context: context,
                                icon: Icons.history_edu_rounded,
                                title: isMl ? "ചരിത്രം കാണുക" : "View History",
                                route: '/history',
                              ),
                            ],
                          ),

                          const SizedBox(height: 28),

                          // 2. USER MANUAL BANNER ← NEW
                          _buildUserManualBanner(context, isMl),

                          const SizedBox(height: 28),

                          // 3. OVERVIEW HEADER
                          _buildSectionHeader(isMl ? "അവലോകനം" : "Overview"),
                          const SizedBox(height: 16),

                          // STATS GRID
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: MediaQuery.of(context).size.width > 600 ? 2 : 1,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: MediaQuery.of(context).size.width > 600 ? 2.2 : 2.6,
                            children: [
                              _buildStatCard(
                                title: isMl ? "ആകെ ശേഖരിച്ച മാലിന്യം" : "Total Waste Collected",
                                value: "42.5 kg",
                                subtitle: isMl ? "ഈ മാസം ലഭിച്ച വിവരങ്ങൾ" : "Updated this month",
                                color: const Color(0xFF2E7D32),
                                icon: Icons.analytics_outlined,
                              ),
                              _buildStatCard(
                                title: isMl ? "പച്ച നാണയങ്ങൾ" : "Green Coins Balance",
                                value: "350 XP",
                                subtitle: isMl ? "മാറ്റിയെടുക്കാൻ ലഭ്യമാണ്" : "Available to redeem",
                                color: const Color(0xFFE65100),
                                icon: Icons.stars_outlined,
                              ),
                            ],
                          ),
                          const SizedBox(height: 40),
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

  // ── USER MANUAL BANNER ────────────────────────────────────────────────────
  Widget _buildUserManualBanner(BuildContext context, bool isMl) {
    return GestureDetector(
      onTap: () => context.go('/manual'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1B4332), Color(0xFF2D6A4F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1B4332).withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon block
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),

            // Text block
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isMl ? 'ഉപഭോക്തൃ മാനുവൽ' : 'User Manual',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isMl
                        ? 'ഈ ആപ്പ് എങ്ങനെ ഉപയോഗിക്കണമെന്ന് 7 ഘട്ടങ്ങളിൽ അറിയൂ'
                        : 'Learn how to use this app in 7 easy steps',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.75),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Right: pill + arrow
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isMl ? '7 ഘട്ടം' : '7 Steps',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── REUSABLE SECTION HEADER ───────────────────────────────────────────────
  Widget _buildSectionHeader(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8),
        ],
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1B4332),
          shadows: [Shadow(color: Colors.white, blurRadius: 12)],
        ),
      ),
    );
  }

  // ── REUSABLE MENU CARD ────────────────────────────────────────────────────
  Widget _buildMenuCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String route,
  }) {
    return Card(
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.15),
      color: Colors.white.withValues(alpha: 0.92),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => context.go(route),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 28, color: const Color(0xFF1B4332)),
              const SizedBox(height: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── REUSABLE STAT CARD ────────────────────────────────────────────────────
  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    return Card(
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.15),
      color: Colors.white.withValues(alpha: 0.92),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            Icon(icon, size: 40, color: color.withValues(alpha: 0.3)),
          ],
        ),
      ),
    );
  }
}