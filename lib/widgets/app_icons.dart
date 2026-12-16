import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Icon + colour for an app in the Apps lock list.
// TODO(api): on a real device the Prime Locker agent sends the installed apps with their own
// icons (from Android's PackageManager). Use those instead of this fixed list.
({IconData icon, Color color}) appStyle(String app) => switch (app) {
      'WhatsApp' => (icon: FontAwesomeIcons.whatsapp, color: const Color(0xFF25D366)),
      'Instagram' => (icon: FontAwesomeIcons.instagram, color: const Color(0xFFE1306C)),
      'YouTube' => (icon: FontAwesomeIcons.youtube, color: const Color(0xFFFF0000)),
      'Facebook' => (icon: FontAwesomeIcons.facebookF, color: const Color(0xFF1877F2)),
      'Snapchat' => (icon: FontAwesomeIcons.snapchat, color: const Color(0xFFF7C600)),
      'Free Fire' => (icon: FontAwesomeIcons.gamepad, color: const Color(0xFFFF7A00)),
      'Chrome' => (icon: FontAwesomeIcons.chrome, color: const Color(0xFF4285F4)),
      'ShareChat' => (icon: FontAwesomeIcons.solidComments, color: const Color(0xFFFF4B5C)),
      'Play Store' => (icon: FontAwesomeIcons.googlePlay, color: const Color(0xFF01875F)),
      'Telegram' => (icon: FontAwesomeIcons.telegram, color: const Color(0xFF229ED9)),
      'Netflix' => (icon: FontAwesomeIcons.film, color: const Color(0xFFE50914)),
      'Prime Video' => (icon: FontAwesomeIcons.amazon, color: const Color(0xFF00A8E1)),
      'JioHotstar' => (icon: FontAwesomeIcons.tv, color: const Color(0xFF1F2B6C)),
      _ => (icon: FontAwesomeIcons.mobileScreen, color: const Color(0xFF5B6B82)),
    };

/// Rounded app icon tile: white glyph on the app's colour.
class AppBrandIcon extends StatelessWidget {
  const AppBrandIcon(this.app, {super.key, this.size = 34});

  final String app;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = appStyle(app);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: s.color, borderRadius: BorderRadius.circular(size * 0.28)),
      child: FaIcon(s.icon, size: size * 0.55, color: Colors.white),
    );
  }
}
