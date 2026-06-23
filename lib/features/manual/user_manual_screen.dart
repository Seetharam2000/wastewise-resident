import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class UserManualScreen extends StatefulWidget {
  const UserManualScreen({super.key});

  @override
  State<UserManualScreen> createState() => _UserManualScreenState();
}

class _UserManualScreenState extends State<UserManualScreen>
    with SingleTickerProviderStateMixin {
  int _activeStep = 0;
  late final PageController _pageController;

  static const List<_ManualStep> _steps = [
    _ManualStep(
      step: '01',
      icon: Icons.language_outlined,
      title: 'Choose Your Language',
      titleMl: 'ഭാഷ തിരഞ്ഞെടുക്കുക',
      description:
          'When you first open WasteWise, select your preferred language — Malayalam or English. You can change this anytime from the top bar toggle on the home screen.',
      descriptionMl:
          'ആദ്യം ആപ്പ് തുറക്കുമ്പോൾ, നിങ്ങളുടെ ഭാഷ തിരഞ്ഞെടുക്കുക — മലയാളം അല്ലെങ്കിൽ ഇംഗ്ലീഷ്. ഹോം സ്‌ക്രീനിലെ ടോഗിൾ ഉപയോഗിച്ച് ഇത് ഏതു സമയത്തും മാറ്റാം.',
      color: Color(0xFF1B4332),
      accentColor: Color(0xFF52B788),
    ),
    _ManualStep(
      step: '02',
      icon: Icons.phone_android_outlined,
      title: 'Verify Your Phone Number',
      titleMl: 'ഫോൺ നമ്പർ സ്ഥിരീകരിക്കുക',
      description:
          'Enter your mobile number and verify it using the OTP sent to your phone. This keeps your account secure and links you to your ward\'s waste collection schedule.',
      descriptionMl:
          'നിങ്ങളുടെ മൊബൈൽ നമ്പർ നൽകി, ഫോണിൽ ലഭിക്കുന്ന OTP ഉപയോഗിച്ച് സ്ഥിരീകരിക്കുക. ഇത് നിങ്ങളുടെ അക്കൗണ്ട് സുരക്ഷിതമാക്കുകയും വാർഡ് ഷെഡ്യൂളുമായി ബന്ധിപ്പിക്കുകയും ചെയ്യും.',
      color: Color(0xFF1565C0),
      accentColor: Color(0xFF64B5F6),
    ),
    _ManualStep(
      step: '03',
      icon: Icons.location_city_outlined,
      title: 'Set Up Your Ward',
      titleMl: 'വാർഡ് സജ്ജീകരിക്കുക',
      description:
          'Select your district, municipality, and ward number. This tells the system exactly where you are so collection requests and vehicle tracking are accurate for your area.',
      descriptionMl:
          'നിങ്ങളുടെ ജില്ല, മുൻസിപ്പാലിറ്റി, വാർഡ് നമ്പർ തിരഞ്ഞെടുക്കുക. ഇത് നിങ്ങളുടെ കൃത്യമായ സ്ഥലം സിസ്റ്റത്തിന് അറിയിക്കുന്നു.',
      color: Color(0xFF6A1B9A),
      accentColor: Color(0xFFCE93D8),
    ),
    _ManualStep(
      step: '04',
      icon: Icons.local_shipping_outlined,
      title: 'Request Waste Collection',
      titleMl: 'മാലിന്യ ശേഖരണം അഭ്യർഥിക്കുക',
      description:
          'Tap "Request Collection" from the Quick Actions grid. Choose your waste type — organic, recyclable, or hazardous — pick a date, and submit. The driver assigned to your ward will be notified.',
      descriptionMl:
          'Quick Actions-ൽ നിന്ന് "ശേഖരണ അഭ്യർത്ഥന" ടാപ്പ് ചെയ്യുക. മാലിന്യ തരം, തീയതി തിരഞ്ഞെടുത്ത് സമർപ്പിക്കുക. നിങ്ങളുടെ വാർഡ് ഡ്രൈവർക്ക് അറിയിപ്പ് ലഭിക്കും.',
      color: Color(0xFF2E7D32),
      accentColor: Color(0xFF81C784),
    ),
    _ManualStep(
      step: '05',
      icon: Icons.location_on_outlined,
      title: 'Track the Collection Vehicle',
      titleMl: 'വാഹനം ട്രാക്ക് ചെയ്യുക',
      description:
          'Use "Track Vehicle" to see the live location of the waste collection truck assigned to your ward on an interactive map. You\'ll know exactly when it\'s near your street.',
      descriptionMl:
          '"വാഹനം ട്രാക്ക് ചെയ്യുക" ഉപയോഗിച്ച് ലൈവ് മാപ്പിൽ ട്രക്കിന്റെ സ്ഥാനം കാണാം. വണ്ടി നിങ്ങളുടെ തെരുവിൽ എത്തുന്നത് മുൻകൂട്ടി അറിയാം.',
      color: Color(0xFFE65100),
      accentColor: Color(0xFFFFB74D),
    ),
    _ManualStep(
      step: '06',
      icon: Icons.report_problem_outlined,
      title: 'Report an Issue',
      titleMl: 'പ്രശ്‌നം റിപ്പോർട്ട് ചെയ്യുക',
      description:
          'Spot illegal dumping, a missed collection, or a broken bin? Tap "Report Issue", add a photo and description, and submit. Your report goes directly to the ward supervisor.',
      descriptionMl:
          'നിയമവിരുദ്ധ മാലിന്യ നിക്ഷേപം, നഷ്ടമായ ശേഖരണം കണ്ടാൽ "പരാതി നൽകുക" ടാപ്പ് ചെയ്ത് ഫോട്ടോയും വിവരണവും സഹിതം സമർപ്പിക്കുക.',
      color: Color(0xFFC62828),
      accentColor: Color(0xFFEF9A9A),
    ),
    _ManualStep(
      step: '07',
      icon: Icons.stars_outlined,
      title: 'Earn & Redeem Green Coins',
      titleMl: 'ഗ്രീൻ കോയിൻ നേടി റിഡീം ചെയ്യുക',
      description:
          'Every successful waste collection earns you Green Coins (XP). Head to the Rewards section to redeem them for vouchers, discounts, or local utility credits. The more you segregate, the more you earn.',
      descriptionMl:
          'ഓരോ ശേഖരണവും ഗ്രീൻ കോയിൻ നേടിത്തരും. Rewards സെക്ഷനിൽ പോയി വൗച്ചറുകൾ, ഡിസ്‌കൗണ്ടുകൾ എന്നിവ നേടാം.',
      color: Color(0xFFF57F17),
      accentColor: Color(0xFFFFF176),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToStep(int index) {
    setState(() => _activeStep = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void _next() {
    if (_activeStep < _steps.length - 1) _goToStep(_activeStep + 1);
  }

  void _prev() {
    if (_activeStep > 0) _goToStep(_activeStep - 1);
  }

  @override
  Widget build(BuildContext context) {
    final isMl = Localizations.localeOf(context).languageCode == 'ml';
    final step = _steps[_activeStep];
    final isLast = _activeStep == _steps.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7F4),
      body: SafeArea(
        child: Column(
          children: [
            // ── HEADER ──────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(8, 12, 20, 12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        size: 20, color: Color(0xFF1B4332)),
                    onPressed: () => context.go('/home'),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isMl ? 'ഉപഭോക്തൃ മാനുവൽ' : 'User Manual',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1B4332),
                          ),
                        ),
                        Text(
                          isMl
                              ? 'WasteWise എങ്ങനെ ഉപയോഗിക്കാം'
                              : 'How to use WasteWise',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Step counter badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: step.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: step.color.withValues(alpha: 0.3), width: 1),
                    ),
                    child: Text(
                      '${_activeStep + 1} / ${_steps.length}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: step.color,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── STEP DOTS ────────────────────────────────────────
            Container(
              color: Colors.white,
              padding: const EdgeInsets.only(bottom: 14, top: 4),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: List.generate(_steps.length, (i) {
                    final isActive = i == _activeStep;
                    final isDone = i < _activeStep;
                    return GestureDetector(
                      onTap: () => _goToStep(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 8),
                        width: isActive ? 36 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: isDone
                              ? _steps[i].color.withValues(alpha: 0.4)
                              : isActive
                                  ? step.color
                                  : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),

            // ── PAGE CONTENT ─────────────────────────────────────
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _steps.length,
                onPageChanged: (i) => setState(() => _activeStep = i),
                itemBuilder: (context, index) {
                  final s = _steps[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Hero card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                s.color,
                                s.color.withValues(alpha: 0.75),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: s.color.withValues(alpha: 0.35),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // Step number + icon
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.step,
                                    style: TextStyle(
                                      fontSize: 56,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white.withValues(alpha: 0.18),
                                      height: 1,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: Icon(s.icon,
                                        size: 36, color: Colors.white),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Title
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  isMl ? s.titleMl : s.title,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Description card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 4,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: s.color,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    isMl ? 'എങ്ങനെ ചെയ്യാം' : 'What to do',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: s.color,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                isMl ? s.descriptionMl : s.description,
                                style: TextStyle(
                                  fontSize: 15,
                                  height: 1.65,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // All steps overview pill list
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isMl ? 'എല്ലാ ഘട്ടങ്ങളും' : 'All Steps',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey.shade500,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ...List.generate(_steps.length, (i) {
                                final st = _steps[i];
                                final isCurrent = i == index;
                                final isCompleted = i < index;
                                return GestureDetector(
                                  onTap: () => _goToStep(i),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: isCurrent
                                          ? st.color.withValues(alpha: 0.08)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isCurrent
                                            ? st.color.withValues(alpha: 0.3)
                                            : Colors.grey.shade100,
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 28,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: isCompleted
                                                ? st.color
                                                : isCurrent
                                                    ? st.color
                                                    : Colors.grey.shade200,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: isCompleted
                                                ? const Icon(Icons.check,
                                                    size: 14,
                                                    color: Colors.white)
                                                : Text(
                                                    '${i + 1}',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: isCurrent
                                                          ? Colors.white
                                                          : Colors.grey
                                                              .shade500,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            isMl ? st.titleMl : st.title,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: isCurrent
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: isCurrent
                                                  ? st.color
                                                  : isCompleted
                                                      ? Colors.grey.shade600
                                                      : Colors.grey.shade400,
                                            ),
                                          ),
                                        ),
                                        if (isCurrent)
                                          Icon(
                                            Icons.chevron_right_rounded,
                                            size: 18,
                                            color: st.color,
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),

                        const SizedBox(height: 100), // space for bottom nav
                      ],
                    ),
                  );
                },
              ),
            ),

            // ── BOTTOM NAVIGATION ────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.07),
                    blurRadius: 12,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Previous button
                  if (_activeStep > 0)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _prev,
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: Text(isMl ? 'മുമ്പത്തേത്' : 'Previous'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: step.color,
                          side: BorderSide(
                              color: step.color.withValues(alpha: 0.4), width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),

                  if (_activeStep > 0) const SizedBox(width: 12),

                  // Next / Done button
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: isLast ? () => context.go('/home') : _next,
                      icon: Icon(
                        isLast
                            ? Icons.check_circle_outline_rounded
                            : Icons.arrow_forward_rounded,
                        size: 18,
                      ),
                      label: Text(
                        isLast
                            ? (isMl ? 'പൂർത്തിയായി' : 'Done')
                            : (isMl ? 'അടുത്തത്' : 'Next'),
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: step.color,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── DATA MODEL ───────────────────────────────────────────────────────────────
class _ManualStep {
  final String step;
  final IconData icon;
  final String title;
  final String titleMl;
  final String description;
  final String descriptionMl;
  final Color color;
  final Color accentColor;

  const _ManualStep({
    required this.step,
    required this.icon,
    required this.title,
    required this.titleMl,
    required this.description,
    required this.descriptionMl,
    required this.color,
    required this.accentColor,
  });
}