import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/ui.dart';
import 'format.dart';

/// Opens the phone dialler.
Future<void> callNumber(BuildContext context, String phone) => _open(context, Uri(scheme: 'tel', path: '+91${_ten(phone)}'));

/// Opens a web link (e.g. a YouTube installation video) in the browser / app.
Future<void> openLink(BuildContext context, String url) => _open(context, Uri.parse(url));

/// Opens WhatsApp chat with this number (falls back to the browser).
Future<void> openWhatsApp(BuildContext context, String phone, {String text = ''}) =>
    _open(context, Uri.parse('https://wa.me/91${_ten(phone)}${text.isEmpty ? '' : '?text=${Uri.encodeComponent(text)}'}'));

/// Opens Google Maps directions to a place.
Future<void> openDirections(BuildContext context, String place) =>
    _open(context, Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${Uri.encodeComponent(place)}'));

String _ten(String phone) {
  final d = digitsOf(phone);
  return d.length > 10 ? d.substring(d.length - 10) : d;
}

Future<void> _open(BuildContext context, Uri uri) async {
  try {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) showToast(context, 'Couldn’t open this on the phone', error: true);
  } catch (_) {
    if (context.mounted) showToast(context, 'Couldn’t open this on the phone', error: true);
  }
}
