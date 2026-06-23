import 'package:flutter/material.dart';
import '../main.dart';

// Brand colors matching the WasteWise UI
const Color brandDarkGreen = Color(0xFF1E4631);
const Color brandLightMint = Color(0xFFF4F9F5);

/// White version for Dark background screens (e.g., Green Splash screens)
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final isMl = Localizations.localeOf(context).languageCode == 'ml';
    return GestureDetector(
      onTap: () {
        final newLocale = isMl
            ? const Locale('en', 'US')
            : const Locale('ml', 'IN');
        WasteWiseApp.of(context)?.setLocale(newLocale); //  Correct inherited method call
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white38),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, color: Colors.white, size: 14),
            const SizedBox(width: 5),
            Text(
              isMl ? 'EN' : 'മല',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Updated Dark version for Light background screens (Use this on your Home Dashboard!)
class LanguageToggleDark extends StatelessWidget {
  const LanguageToggleDark({super.key});

  @override
  Widget build(BuildContext context) {
    final isMl = Localizations.localeOf(context).languageCode == 'ml';
    return GestureDetector(
      onTap: () {
        final newLocale = isMl
            ? const Locale('en', 'US')
            : const Locale('ml', 'IN');
        WasteWiseApp.of(context)?.setLocale(newLocale); //  Correct instance-level call
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          // Subtle mint tint background so it looks premium and stands out from standard cards
          color: brandLightMint, 
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: brandDarkGreen.withValues(alpha: 0.25), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, color: brandDarkGreen, size: 14),
            const SizedBox(width: 5),
            Text(
              isMl ? 'EN' : 'മല',
              style: const TextStyle(
                color: brandDarkGreen, // Forest green text ensures high contrast visibility
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}