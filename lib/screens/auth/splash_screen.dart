import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/app_store.dart';
import '../../l10n/app_localizations.dart';

/// R-06 · Splash
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Reuse the saved sign-in (and load the store's data) while the logo shows.
    Future.wait([store.restoreSession(), Future.delayed(const Duration(milliseconds: 1200))]).then((r) async {
      if (!mounted) return;
      final (mobile, hasMpin) = await store.loginHint();
      if (!mounted) return;
      // When an MPIN is set, always ask for it before showing the app — even if the
      // saved session is still valid. Gate on the MPIN ALONE: the saved mobile is only for
      // display, and requiring it meant a missing mobile silently skipped the MPIN lock.
      if (hasMpin && r.first == true) {
        Navigator.of(context).pushReplacementNamed(Routes.loginMpin, arguments: mobile ?? '');
        return;
      }
      if (r.first == true) {
        // Session still valid and no MPIN set: go straight in.
        Navigator.of(context).pushReplacementNamed(Routes.home);
      } else {
        // No live session (or session expired): full login with the password.
        Navigator.of(context).pushReplacementNamed(Routes.login);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.splash),
        padding: const EdgeInsets.fromLTRB(28, 0, 28, 44),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset('assets/images/prime-locker-pro-logo.png', width: 220, height: 216, fit: BoxFit.contain),
                      const SizedBox(height: 28),
                      Text(AppLocalizations.of(context).authRetailerApp, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 2, color: AppColors.gold)),
                      const SizedBox(height: 10),
                      Container(
                        width: 56,
                        height: 1,
                        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0x00D4A537), AppColors.gold, Color(0x00D4A537)])),
                      ),
                      const SizedBox(height: 10),
                      Text(AppLocalizations.of(context).authSecureToday, style: const TextStyle(fontSize: 14, color: Color(0xFFB9C6DA))),
                    ],
                  ),
                ),
              ),
              Text(AppLocalizations.of(context).authPoweredBy, style: const TextStyle(fontSize: 12, color: Color(0xFF93A3BC))),
              const SizedBox(height: 4),
              const Text('Prime Locker Pro', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.gold)),
            ],
          ),
        ),
      ),
    );
  }
}
