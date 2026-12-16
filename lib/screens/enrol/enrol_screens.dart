import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/api_config.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../widgets/sheets.dart';
import '../../widgets/ui.dart';
import 'enrol_start_screen.dart';

/// R-09 · Connect device. Last enrolment step; the flow depends on [EnrolDraft.mode]:
///  * New mobile: shows the provisioning QR; the phone scans it on its welcome screen.
///  * Running mobile / Smart TV: the Prime Locker app on the device shows a pairing QR,
///    and the retailer scans it here with the camera (or types the pairing code).
class EnrolQrScreen extends StatefulWidget {
  const EnrolQrScreen({super.key, required this.draft});

  final EnrolDraft draft;

  @override
  State<EnrolQrScreen> createState() => _EnrolQrScreenState();
}

enum _Scan { idle, scanning, found }

class _EnrolQrScreenState extends State<EnrolQrScreen> with SingleTickerProviderStateMixin {
  Timer? poll;
  bool connected = false;
  String? error;
  _Scan scan = _Scan.idle;
  late final AnimationController beam = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  EnrolDraft get d => widget.draft;
  bool get retailerScans => d.mode.retailerScans;

  @override
  void initState() {
    super.initState();
    // New mobile — TODO(api): POST /retailer/enrolments returns the QR payload; then poll
    // GET /retailer/enrolments/:id every few seconds until the phone checks in.
    // Mock: the phone connects after 5 seconds.
    if (!retailerScans && ApiConfig.useMock) {
      poll = Timer(const Duration(seconds: 5), _onConnected);
    }
  }

  @override
  void dispose() {
    poll?.cancel();
    beam.dispose();
    super.dispose();
  }

  Future<void> _onConnected() async {
    if (!mounted) return;
    setState(() {
      connected = true;
      error = null;
    });
    try {
      final c = await store.enrol(d);
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(Routes.enrolDone, arguments: c.id);
    } on AppError catch (e) {
      if (mounted) {
        setState(() {
          error = e.message;
          connected = false;
          scan = _Scan.idle;
        });
      }
    }
  }

  // TODO(api): open the camera with mobile_scanner, read the pairing QR the device shows
  // (it carries the device id + one-time token), then POST /retailer/enrolments/:id/pair.
  // Mock: "finds" the device after 2.5 seconds.
  void _startScan() {
    setState(() {
      scan = _Scan.scanning;
      error = null;
    });
    beam.repeat(reverse: true);
    poll?.cancel();
    poll = Timer(const Duration(milliseconds: 2500), _found);
  }

  void _stopScan() {
    poll?.cancel();
    beam.stop();
    setState(() => scan = _Scan.idle);
  }

  void _found() {
    if (!mounted) return;
    beam.stop();
    setState(() => scan = _Scan.found);
    poll = Timer(const Duration(milliseconds: 700), _onConnected);
  }

  Future<void> _enterCode() async {
    final code = await inputSheet(
      context,
      title: 'Enter pairing code',
      subtitle: 'Shown under the QR in the Prime Locker app on the ${d.type.noun}.',
      label: 'Pairing code',
      hint: 'e.g. 4K7-92Q',
      action: 'Pair ${d.type.noun}',
      maxLength: 8,
    );
    if (code == null || !mounted) return;
    if (code.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').length != 6) {
      showToast(context, 'The pairing code has 6 letters and numbers.', error: true);
      return;
    }
    // TODO(api): POST /retailer/enrolments/:id/pair { code }
    _found();
  }

  /// Placeholder payloads. The real ones come from the backend.
  String get _provisionQr => 'PRIME-LOCKER-ENROL|${d.type.name}|${d.imei1}|${d.phone}';
  static const _appLink = 'https://primelocker.in/app';

  List<String> get _steps {
    final name = d.name.split(' ').first;
    final model = d.model;
    return switch (d.mode) {
      EnrolMode.newMobile => d.type == DeviceType.iphone
          ? [
              "Switch on $name's $model. It must be added to Apple Business Manager first.",
              'Connect to Wi-Fi. The iPhone shows “Remote Management”. Tap Enrol.',
              'Or open the Camera and scan this code to finish setup.',
            ]
          : [
              "Switch on $name's new $model. If it was used before, factory-reset it first.",
              'On the welcome screen, tap the same spot 6 times to open the QR scanner.',
              'Scan this code and connect to Wi-Fi. Prime Locker installs by itself.',
            ],
      EnrolMode.runningMobile => [
          "On $name's $model, open the camera and scan the download code, or go to primelocker.in/app.",
          'Install and open Prime Locker. Allow every permission it asks for.',
          'The app shows a pairing QR. Tap Scan below and point your camera at it.',
        ],
      EnrolMode.tv => [
          "Connect $name's $model to Wi-Fi.",
          'Open Play Store on the TV and install “Prime Locker TV”. No Play Store? Open primelocker.in/tv in the TV browser.',
          'Open the app. It shows a pairing QR. Tap Scan below and point your camera at the TV.',
        ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final steps = _steps;
    final noun = d.type.noun;
    return AppScreen(
      title: retailerScans ? 'Scan the $noun' : 'Enrol $noun',
      onBack: () async {
        final leave = await confirmSheet(
          context,
          title: 'Stop enrolment?',
          message: 'The $noun hasn’t connected yet. Nothing is saved and no key is used.',
          confirmLabel: 'Stop',
          danger: true,
        );
        if (leave && context.mounted) Navigator.of(context).pop();
      },
      bottom: retailerScans
          ? PrimaryButton(
              label: switch (scan) {
                _Scan.idle => 'Scan $noun QR',
                _Scan.scanning => 'Stop scanning',
                _Scan.found => 'Connecting…',
              },
              icon: scan == _Scan.idle ? Icons.qr_code_scanner_rounded : null,
              busy: scan == _Scan.found,
              onPressed: switch (scan) {
                _Scan.idle => _startScan,
                _Scan.scanning => _stopScan,
                _Scan.found => null,
              },
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          ModeChip(mode: d.mode),
          const SizedBox(height: 16),
          Text(retailerScans ? 'Pair the $noun' : 'Set up the $noun', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          for (var i = 0; i < steps.length; i++) _StepRow(n: i + 1, text: steps[i]),
          const SizedBox(height: 8),
          if (retailerScans) ...[
            if (d.mode == EnrolMode.runningMobile) ...[
              const _DownloadCard(link: _appLink),
              const SizedBox(height: 16),
            ],
            _Viewfinder(state: scan, beam: beam, noun: noun, onTap: scan == _Scan.idle ? _startScan : null),
            const SizedBox(height: 4),
            Center(
              child: TextButton.icon(
                onPressed: scan == _Scan.idle ? _enterCode : null,
                icon: const Icon(Icons.keyboard_alt_outlined, size: 18),
                label: const Text('Camera not working? Enter code'),
                style: TextButton.styleFrom(foregroundColor: AppColors.blue),
              ),
            ),
          ] else ...[
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0x99D4A537), width: 1.5),
                  boxShadow: AppShadows.raised,
                ),
                child: QrImageView(
                  data: _provisionQr,
                  size: 220,
                  backgroundColor: AppColors.white,
                  eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.navyDeep),
                  dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AppColors.navyDeep),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _WaitingStrip(connected: connected, noun: noun, idLine: d.type == DeviceType.android ? 'IMEI ${digitsOf(d.imei1)}' : 'Serial ${d.imei1.toUpperCase()}'),
          ],
          if (error != null) ...[const SizedBox(height: 12), NoteBox(tone: Tone.bad, icon: Icons.error_outline_rounded, text: error!)],
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).pushNamed(Routes.newRequest),
              icon: const Icon(Icons.support_agent_outlined, size: 18),
              label: const Text('Having trouble? Get help'),
              style: TextButton.styleFrom(foregroundColor: AppColors.muted),
            ),
          ),
          if (ApiConfig.useMock)
            Text(
              retailerScans ? 'Demo: scanning finds the $noun after 2 seconds.' : 'Demo: the phone connects by itself after 5 seconds.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.faint),
            ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.n, required this.text});

  final int n;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: const BoxDecoration(gradient: AppGradients.navy, shape: BoxShape.circle),
            child: Text('$n', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.white)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, height: 1.45, color: AppColors.ink2))),
        ],
      ),
    );
  }
}

class _WaitingStrip extends StatelessWidget {
  const _WaitingStrip({required this.connected, required this.noun, required this.idLine});

  final bool connected;
  final String noun;
  final String idLine;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: connected ? AppColors.okBg : AppColors.field, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          if (connected)
            const Icon(Icons.check_circle_rounded, color: AppColors.ok)
          else
            const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.navy)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(connected ? 'Connected · finishing setup…' : 'Waiting for the $noun…', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                Text(idLine, style: kMono.copyWith(fontSize: 12.5, color: AppColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Small QR the customer's running phone scans to download the Prime Locker app.
class _DownloadCard extends StatelessWidget {
  const _DownloadCard({required this.link});

  final String link;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.line)),
            child: QrImageView(
              data: link,
              size: 76,
              padding: EdgeInsets.zero,
              eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.navyDeep),
              dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AppColors.navyDeep),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Download code', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                SizedBox(height: 2),
                Text('Customer scans this with the phone camera to get the Prime Locker app.', style: TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.muted)),
                SizedBox(height: 4),
                Text('primelocker.in/app', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.blue)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Camera area. Mock for now; replace the inside with MobileScanner when the camera package is added.
class _Viewfinder extends StatelessWidget {
  const _Viewfinder({required this.state, required this.beam, required this.noun, this.onTap});

  final _Scan state;
  final Animation<double> beam;
  final String noun;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final found = state == _Scan.found;
    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 1.15,
        child: Container(
          decoration: BoxDecoration(
            gradient: const RadialGradient(center: Alignment(0, -0.2), radius: 1.0, colors: [Color(0xFF173F70), AppColors.navyDeep]),
            borderRadius: BorderRadius.circular(22),
            boxShadow: AppShadows.strong,
          ),
          child: LayoutBuilder(
            builder: (context, box) {
              final side = box.maxHeight * 0.62;
              return Stack(
                alignment: Alignment.center,
                children: [
                  // Target square with gold corners.
                  SizedBox(
                    width: side,
                    height: side,
                    child: CustomPaint(painter: _CornersPainter(color: found ? const Color(0xFF1FB077) : AppColors.gold)),
                  ),
                  if (state == _Scan.scanning)
                    AnimatedBuilder(
                      animation: beam,
                      builder: (context, _) => Positioned(
                        top: (box.maxHeight - side) / 2 + 8 + (side - 16) * beam.value,
                        child: Container(
                          width: side - 24,
                          height: 2,
                          decoration: BoxDecoration(
                            color: AppColors.goldLight,
                            boxShadow: [BoxShadow(color: AppColors.gold.withAlpha(0xAA), blurRadius: 12, spreadRadius: 1)],
                          ),
                        ),
                      ),
                    ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        found ? Icons.check_circle_rounded : (state == _Scan.scanning ? Icons.qr_code_2_rounded : Icons.photo_camera_outlined),
                        size: found ? 52 : 44,
                        color: found ? const Color(0xFF1FB077) : const Color(0x80FFFFFF),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        switch (state) {
                          _Scan.idle => 'Tap to scan the $noun',
                          _Scan.scanning => 'Point at the QR on the $noun',
                          _Scan.found => '${noun[0].toUpperCase()}${noun.substring(1)} found',
                        },
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.white),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CornersPainter extends CustomPainter {
  const _CornersPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const l = 26.0;
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(0, l)..lineTo(0, 0)..lineTo(l, 0)
      ..moveTo(w - l, 0)..lineTo(w, 0)..lineTo(w, l)
      ..moveTo(w, h - l)..lineTo(w, h)..lineTo(w - l, h)
      ..moveTo(l, h)..lineTo(0, h)..lineTo(0, h - l);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_CornersPainter old) => old.color != color;
}

/// R-10 · Enrolment complete
class EnrolDoneScreen extends StatelessWidget {
  const EnrolDoneScreen({super.key, required this.customerId});

  final String customerId;

  void _home(BuildContext context) => Navigator.of(context).popUntil((r) => r.settings.name == Routes.home || r.isFirst);

  @override
  Widget build(BuildContext context) {
    final c = store.customer(customerId);
    final e = c.emi;
    return Scaffold(
      body: Stack(
        children: [
          const Positioned(left: 0, right: 0, top: 0, height: 260, child: IgnorePointer(child: CustomPaint(painter: RingsPainter()))),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
                    children: [
                      Center(
                        child: Container(
                          width: 84,
                          height: 84,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF1FB077), Color(0xFF0B7A4E)]),
                            boxShadow: [BoxShadow(color: Color(0x400B7A4E), blurRadius: 24, offset: Offset(0, 10))],
                          ),
                          child: const Icon(Icons.verified_user_rounded, color: AppColors.white, size: 42),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text('${c.device.model} is protected', textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Text(
                        '${c.firstName} can start using the ${c.device.type.noun}. We’ll send a WhatsApp message with the EMI details.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted),
                      ),
                      const SizedBox(height: 24),
                      AppCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: Column(
                          children: [
                            KeyValueRow('Customer', c.name),
                            KeyValueRow('Down payment', '${inr(e.down)} · received'),
                            KeyValueRow('EMI', '${inr(e.amount)} × ${e.months} months'),
                            KeyValueRow('First due', longDate(e.firstDue)),
                            const KeyValueRow('Controls', 'All active', valueColor: AppColors.ok, last: true),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          label: 'View device',
                          height: 52,
                          onPressed: () {
                            final nav = Navigator.of(context);
                            nav.popUntil((r) => r.settings.name == Routes.home || r.isFirst);
                            nav.pushNamed(Routes.device, arguments: c.id);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: PrimaryButton(label: 'Done', onPressed: () => _home(context))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
