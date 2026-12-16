import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colours from the Prime Locker retailer app designs (R-01 to R-29).
class AppColors {
  static const ink = Color(0xFF07182E);
  static const ink2 = Color(0xFF3A4A60);
  static const muted = Color(0xFF5B6B82);
  static const faint = Color(0xFF8A97AB);
  static const line = Color(0xFFE6EAF2);
  static const line2 = Color(0xFFDCE3EE);
  static const divider = Color(0xFFEEF1F6);
  static const field = Color(0xFFF6F8FC);
  static const white = Color(0xFFFFFFFF);

  /// Light grey page background (client home design). Cards stay white.
  static const bg = Color(0xFFF5F7FA);

  /// Beige corner shape on tiles.
  static const beige = Color(0xFFEADBB6);

  static const navy = Color(0xFF07182E);
  static const navyLight = Color(0xFF0D294A);
  static const navyDeep = Color(0xFF040E1D);

  static const gold = Color(0xFFD8AA36);
  static const goldLight = Color(0xFFEBCB72);
  static const goldText = Color(0xFFB48A22);

  static const blue = Color(0xFF168BFF);
  static const blueTint = Color(0xFFE8F3FF);
  static const tabTint = Color(0xFFEAF4FF);

  static const ok = Color(0xFF12A36B);
  static const okBg = Color(0xFFE7F7F0);
  static const bad = Color(0xFFD93A3F);
  static const badBg = Color(0xFFFDECEC);
  static const warn = Color(0xFFA87912);
  static const warnBg = Color(0xFFFBF3DF);
  static const muteBg = Color(0xFFEEF1F6);
  static const purple = Color(0xFF6E56F5);
  static const purpleBg = Color(0xFFF0ECFF);
  static const teal = Color(0xFF0E9F92);
  static const tealBg = Color(0xFFE1F6F3);
  static const pink = Color(0xFFE2506A);
  static const pinkBg = Color(0xFFFFECEE);
  static const lockRed = Color(0xFFE5484D);
}

class AppGradients {
  /// Primary buttons, progress steps, toggles.
  static const navy = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.navyLight, AppColors.navy, AppColors.navyDeep],
    stops: [0, 0.55, 1],
  );

  /// Prime QR tile and centre tab button.
  static const navyDiagonal = LinearGradient(
    begin: Alignment(-0.6, -1),
    end: Alignment(0.6, 1),
    colors: [AppColors.navyLight, AppColors.navyDeep],
  );

  static const gold = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.goldLight, AppColors.gold],
  );

  /// "September collection" card on Home.
  static const collection = LinearGradient(
    begin: Alignment(-0.5, -1),
    end: Alignment(0.5, 1),
    colors: [Color(0xFF0D294A), Color(0xFF07182E)],
  );

  static const progress = LinearGradient(
    colors: [Color(0xFF17AD9D), Color(0xFF0B6FD6), Color(0xFF7258F0)],
    stops: [0, 0.55, 1],
  );

  static const splash = RadialGradient(
    center: Alignment(0, -0.24),
    radius: 1.1,
    colors: [Color(0xFF14396A), AppColors.navyLight, AppColors.navyDeep],
    stops: [0, 0.45, 1],
  );
}

/// Coloured icon tiles (Home shortcuts, login options).
class TileTone {
  const TileTone(this.from, this.to);
  final Color from;
  final Color to;

  LinearGradient get gradient => LinearGradient(
        begin: const Alignment(-0.7, -1),
        end: const Alignment(0.7, 1),
        colors: [from, to],
      );

  List<BoxShadow> get shadow => [BoxShadow(color: to.withAlpha(0x40), blurRadius: 14, offset: const Offset(0, 6))];

  // Client reference: dark navy icon chips everywhere, red for alerts.
  static const _navyFrom = Color(0xFF0D294A);
  static const _navyTo = Color(0xFF07182E);
  static const blue = TileTone(_navyFrom, _navyTo);
  static const purple = TileTone(_navyFrom, _navyTo);
  static const gold = TileTone(Color(0xFFE2B74C), Color(0xFFB98C22));
  static const green = TileTone(_navyFrom, _navyTo);
  static const pink = TileTone(Color(0xFFFF6B6B), Color(0xFFE5484D));
  static const teal = TileTone(_navyFrom, _navyTo);
}

/// Light tinted icon chips (device controls, actions).
class SoftTone {
  const SoftTone(this.bg, this.fg);
  final Color bg;
  final Color fg;

  static const red = SoftTone(AppColors.pinkBg, AppColors.pink);
  static const blue = SoftTone(AppColors.blueTint, AppColors.blue);
  static const purple = SoftTone(AppColors.purpleBg, AppColors.purple);
  static const teal = SoftTone(AppColors.tealBg, AppColors.teal);
  static const gold = SoftTone(Color(0xFFFBF2DC), Color(0xFF9A7414));
  static const green = SoftTone(AppColors.okBg, AppColors.ok);

  /// Avatar colours, picked by customer.
  static const avatars = [
    SoftTone(AppColors.warnBg, AppColors.warn),
    SoftTone(AppColors.blueTint, AppColors.blue),
    SoftTone(AppColors.okBg, AppColors.ok),
    SoftTone(AppColors.purpleBg, AppColors.purple),
  ];
}

class AppShadows {
  static const card = [BoxShadow(color: Color(0x0F07182E), blurRadius: 16, offset: Offset(0, 6))];
  static const raised = [BoxShadow(color: Color(0x1407182E), blurRadius: 22, offset: Offset(0, 8))];
  static const strong = [BoxShadow(color: Color(0x40060B16), blurRadius: 30, offset: Offset(0, 14))];
}

const kMono = TextStyle(fontFamily: 'monospace', fontFamilyFallback: ['Menlo', 'Courier']);

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.navy, primary: AppColors.navy, surface: AppColors.white),
    scaffoldBackgroundColor: AppColors.bg,
  );
  return base.copyWith(
    textTheme: GoogleFonts.robotoTextTheme(base.textTheme).apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: GoogleFonts.roboto(fontSize: 14, color: AppColors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: AppColors.navy),
  );
}
