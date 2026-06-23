import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/language_toggle.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnim;
  String _ward = 'Ward 5';
  String _district = 'Thrissur';
  final int _etaMinutes = 18;

  final List<Map<String, dynamic>> _steps = [
    {'label': 'Pickup scheduled', 'labelMl': 'ശേഖരണം ഷെഡ്യൂൾ ചെയ്തു', 'done': true, 'time': '7:00 AM'},
    {'label': 'Worker departed', 'labelMl': 'തൊഴിലാളി പുറപ്പെട്ടു', 'done': true, 'time': '8:12 AM'},
    {'label': 'On the way', 'labelMl': 'വഴിയിൽ', 'done': true, 'time': 'Now'},
    {'label': 'Arrived', 'labelMl': 'എത്തി', 'done': false, 'time': '~8:30 AM'},
    {'label': 'Collection complete', 'labelMl': 'ശേഖരണം പൂർത്തിയായി', 'done': false, 'time': '--'},
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.0).animate(_controller);
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _ward = prefs.getString('ward') ?? 'Ward 5';
      _district = prefs.getString('district') ?? 'Thrissur';
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMl = Localizations.localeOf(context).languageCode == 'ml';
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(
        title: Text(isMl ? 'വാഹനം ട്രാക്ക് ചെയ്യുക' : 'Track Vehicle', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        // FIXED: Replaced default hard navigation routing path structure with 
        // a clean validation pop to avoid hitting splash screens sequentially
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: LanguageToggle(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Simulated Map Environment
            Container(
              height: 220,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF1B5E20).withValues(alpha: 0.2)),
              ),
              clipBehavior: Clip.hardEdge,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(color: const Color(0xFFE8F5E9)),
                  ),
                  Positioned.fill(
                    child: CustomPaint(painter: _RoutePainter()),
                  ),
                  // Animated Truck Location
                  Positioned(
                    top: 110,
                    left: 90,
                    child: ScaleTransition(
                      scale: _pulseAnim,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Color(0xFF1B5E20),
                          shape: BoxShape.circle,
                        ),
                        child: const Text('🚛', style: TextStyle(fontSize: 20)),
                      ),
                    ),
                  ),
                  // Resident Destination Pin
                  Positioned(
                    top: 60,
                    right: 60,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.home, color: Color(0xFF1B5E20), size: 20),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Status Summary Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(12)),
                    child: const Center(child: Text('⏱️', style: TextStyle(fontSize: 24))),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isMl ? 'ഏകദേശ സമയം' : 'Estimated Arrival', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                        const SizedBox(height: 4),
                        Text('$_etaMinutes ${isMl ? 'മിനിറ്റ്' : 'Minutes'} ($_ward, $_district)',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Timeline Sequence
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _steps.length,
              itemBuilder: (context, index) {
                final step = _steps[index];
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Icon(
                          step['done'] ? Icons.check_circle : Icons.radio_button_unchecked,
                          color: step['done'] ? const Color(0xFF1B5E20) : Colors.grey,
                        ),
                        if (index != _steps.length - 1)
                          Container(width: 2, height: 40, color: step['done'] ? const Color(0xFF1B5E20) : Colors.grey.shade300),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(isMl ? step['labelMl'] : step['label'],
                              style: TextStyle(
                                  fontWeight: step['done'] ? FontWeight.bold : FontWeight.normal,
                                  color: step['done'] ? Colors.black : Colors.grey)),
                          Text(step['time'], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ],
                );
              },
            )
          ],
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1B5E20).withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;
    final path = Path()
      ..moveTo(20, size.height - 20)
      ..lineTo(100, 120)
      ..lineTo(size.width - 70, 75);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}