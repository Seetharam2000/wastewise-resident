import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, 
      appBar: AppBar(
        title: const Text(
          'Green Rewards',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
      ),
      body: Stack(
        children: [
          // 1. Immersive Backwaters Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/image_9a0139.webp',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Safe fallback background container if image asset is missing
                return Container(color: const Color(0xFF0A2F1D));
              },
            ),
          ),
          
          // 2. Dark Green Tint Overlay
          Positioned.fill(
            child: Container(
              color: const Color(0xFF1B5E20).withValues(alpha: 0.75),
            ),
          ),

          // 3. Scrollable Foreground Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Balance Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'YOUR BALANCE',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          '450',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Earn 100 more points to unlock ₹50 wallet award',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),
                  
                  // Section Header: My Badges
                  const Text(
                    'My Badges',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Badges Layout
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildBadgeItem('Starter', Icons.eco),
                      _buildBadgeItem('7 Day Streak', Icons.bolt),
                      _buildBadgeItem('Eco Warrior', Icons.verified_user),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Section Header: Available Redemptions
                  const Text(
                    'Available Redemptions',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Item 1: KSRTC Travel Discount
                  _buildRedeemTile(
                    context: context,
                    title: 'KSRTC Travel Discount',
                    points: '200 Pts',
                  ),
                  
                  const SizedBox(height: 14),

                  // Item 2: KSEB Bill Waiver
                  _buildRedeemTile(
                    context: context,
                    title: 'KSEB Bill Waiver (₹50)',
                    points: '350 Pts',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper builder for circular badge graphics with descriptive icon layout
  static Widget _buildBadgeItem(String title, IconData icon) {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            color: const Color(0xFF1B5E20),
            size: 32,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // Helper builder for modular list item redemption blocks
  static Widget _buildRedeemTile({
    required BuildContext context,
    required String title,
    required String points,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 20.0),
        child: Row(
          children: [
            // Text Meta Configuration Block
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    points,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // CTA Interactive Action Element
            ElevatedButton(
              onPressed: () {
                // FIXED: Set amount to 0.0 and added 'isRedeemMode: true' extra parameters
                context.push(
                  '/payment',
                  extra: {
                    'amount': 0.0,
                    'serviceType': title,
                    'isRedeemMode': true,
                    'metaData': {
                      'type': 'reward_redemption',
                      'pointsCost': points,
                      'claimedAt': DateTime.now().toIso8601String(),
                    }
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              child: const Text(
                'Redeem',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}