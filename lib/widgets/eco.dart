import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../data/models.dart';

/// The three groups in "Device Ecosystem" and the key wallet (client request):
/// Android (MDM / QR setup) · iOS · DLC Locker (RocketPay, Google Device Lock).
enum EcoPlatform { android, ios, dlc }

extension DeviceEco on Device {
  EcoPlatform get eco {
    if (type == DeviceType.iphone || lockProvider == 'APPLE_MDM') return EcoPlatform.ios;
    if (viaRocketPay) return EcoPlatform.dlc;
    return EcoPlatform.android;
  }
}

class EcoStyle {
  static String name(EcoPlatform p) => switch (p) {
        EcoPlatform.android => 'Android',
        EcoPlatform.ios => 'iOS',
        EcoPlatform.dlc => 'DLC Locker',
      };

  /// Prefix of the enrolment keys for this platform (AND-…, IOS-…, DLC-…).
  static String keyPrefix(EcoPlatform p) => switch (p) {
        EcoPlatform.android => 'AND-',
        EcoPlatform.ios => 'IOS-',
        EcoPlatform.dlc => 'DLC-',
      };

  static Color color(EcoPlatform p) => switch (p) {
        EcoPlatform.android => const Color(0xFF2BB673),
        EcoPlatform.ios => const Color(0xFF168BFF),
        EcoPlatform.dlc => const Color(0xFF4285F4),
      };

  static IconData icon(EcoPlatform p) => switch (p) {
        EcoPlatform.android => Icons.android_rounded,
        EcoPlatform.ios => Icons.apple_rounded,
        EcoPlatform.dlc => FontAwesomeIcons.google,
      };

  /// FontAwesome glyphs look larger than Material ones at the same size.
  static double iconScale(EcoPlatform p) => p == EcoPlatform.dlc ? 0.5 : 0.6;
}
