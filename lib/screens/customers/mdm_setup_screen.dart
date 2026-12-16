import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/routes.dart';
import '../../l10n/app_localizations.dart';
import '../../core/format.dart';
import '../../data/api_config.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../widgets/brand.dart';
import '../home/customer_qr_screen.dart' show showCustomerAppSteps;

/// Which way the retailer is setting up the phone.
enum SetupMethod { newDevice, runningDevice }

/// Partner MDM setup. Two methods, chosen by a toggle:
///  • New device  → 6/7-tap factory-reset flow, scan the Service App QR (qr_service_app).
///  • Running device → scan the running-device QR on an already-used phone (qr_running_device);
///    the customer then signs into the customer app with the IMEI.
/// Shown right after Add Customer, and later from Customer details while the phone isn't set up.
class MdmSetupScreen extends StatefulWidget {
  const MdmSetupScreen({super.key, required this.customerId, this.initialMethod});

  final String customerId;

  /// Pre-selects New vs Running when opened from Add Customer's Device Setup toggle.
  final SetupMethod? initialMethod;

  @override
  State<MdmSetupScreen> createState() => _MdmSetupScreenState();
}

class _MdmSetupScreenState extends State<MdmSetupScreen> {
  bool checking = false;
  bool shownAppSteps = false;
  bool wireless = false; // running device: Normal QR vs Wireless
  late SetupMethod method = widget.initialMethod ?? SetupMethod.newDevice;

  /// Full-screen, enlarged QR on a white background (rotatable to landscape) for easy scanning.
  void _showQrFullscreen(BuildContext context, String data, {bool forceEncode = false}) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.white,
      builder: (ctx) => GestureDetector(
        onTap: () => Navigator.pop(ctx),
        child: Container(
          color: Colors.white,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(width: 320, height: 320, child: _QrView(data: data, forceEncode: forceEncode)),
              const SizedBox(height: 18),
              Text(AppLocalizations.of(context).mdmFsHint,
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Color(0xFF5B6B82))),
              const SizedBox(height: 10),
              Text(AppLocalizations.of(context).mdmFsClose, style: const TextStyle(fontSize: 12.5, color: Color(0xFF9AA6BA))),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _check() async {
    final l = AppLocalizations.of(context);
    setState(() => checking = true);
    try {
      // Ask the server to pull live status from the provider (is the phone enrolled yet?).
      final c = await store.syncDeviceStatus(widget.customerId);
      if (!mounted) return;
      if (c != null && c.device.activated) {
        brandSnack(context, l.mdmPhoneReady.replaceAll('%name%', c.firstName));
        await _finish(c);
      } else {
        brandSnack(context, l.mdmNotReady);
      }
    } catch (e) {
      if (mounted) brandSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => checking = false);
    }
  }

  /// Leaving setup: show the customer app QR once (Step 1 / Step 2), then Customer details.
  Future<void> _finish(Customer c) async {
    if (!shownAppSteps) {
      shownAppSteps = true;
      await showCustomerAppSteps(context, c);
      if (!mounted) return;
    }
    Navigator.of(context).pushReplacementNamed(Routes.customer, arguments: c.id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = store.tryCustomer(widget.customerId);
    final newDevice = method == SetupMethod.newDevice;
    final steps = newDevice
        ? <(String, String)>[('1', l.mdmNew1), ('2', l.mdmNew2), ('3', l.mdmNew3), ('4', l.mdmNew4), ('5', l.mdmNew5)]
        : wireless
            ? <(String, String)>[('1', l.mdmWifi1), ('2', l.mdmWifi2), ('3', l.mdmWifi3), ('4', l.mdmWifi4)]
            : <(String, String)>[('1', l.mdmOld1), ('2', l.mdmOld2), ('3', l.mdmOld3), ('4', l.mdmOld4)];
    // New device shows the REAL device-owner DPC enrolment QR (qr_test_dpc) for the factory-reset
    // 7-tap. Fall back to the Android Enterprise setup QR, then the legacy service-app QR.
    // Running device (#8): Normal mode = scan to download & install the Prime Locker DPC apk;
    // Wireless mode keeps the server's wireless-activation QR.
    final qr = c == null
        ? ''
        : (newDevice
            ? (c.device.dpcQr ?? c.device.qrCodeUrl ?? c.device.serviceAppQr ?? '')
            : (wireless
                ? (c.device.runningDeviceQr ?? '')
                : ApiConfig.runningDpcApkUrl));
    // The apk URL must be drawn as a QR, not fetched as an image.
    final encodeQr = qr == ApiConfig.runningDpcApkUrl;

    return BrandScaffold(
      title: l.mdmTitle,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
        children: [
          GoldCard(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  c == null ? l.mdmCustomerNotFound : '${c.name} · ${c.device.model}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white),
                ),
                if (c != null && c.device.imei1.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(l.mdmImeiLine.replaceAll('%imei%', ltr(c.device.imei1)), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13.5, color: Brand.sub)),
                ],
                const SizedBox(height: 14),
                // The New/Running choice is made on Add Customer; only show this toggle when
                // the screen is opened directly without a pre-selected method.
                if (widget.initialMethod == null) ...[
                  _MethodToggle(method: method, onChanged: (m) => setState(() => method = m)),
                  const SizedBox(height: 10),
                ],
                if (!newDevice) _RunningModeToggle(wireless: wireless, onChanged: (w) => setState(() => wireless = w)),
                const SizedBox(height: 16),
                Text(
                  newDevice ? l.mdmHdrNew : wireless ? l.mdmHdrWifi : l.mdmHdrOld,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Brand.gold, letterSpacing: 0.4),
                ),
                const SizedBox(height: 10),
                Center(
                  child: GestureDetector(
                    onTap: qr.isEmpty ? null : () => _showQrFullscreen(context, qr, forceEncode: encodeQr),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: qr.isEmpty
                          ? SizedBox(
                              width: 250,
                              height: 250,
                              child: Center(
                                child: Text(
                                  newDevice ? l.mdmNoQrNew : l.mdmNoQrRunning,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 14, color: Color(0xFF5B6B82)),
                                ),
                              ),
                            )
                          : _QrView(data: qr, forceEncode: encodeQr),
                    ),
                  ),
                ),
                if (qr.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(l.mdmTapEnlarge,
                      textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Brand.sub)),
                ],
                const SizedBox(height: 18),
                Text(
                  newDevice ? l.mdmSubNew : wireless ? l.mdmSubWifi : l.mdmSubOld,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Brand.gold),
                ),
                const SizedBox(height: 10),
                for (final (n, t) in steps)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(gradient: Brand.goldGradient, shape: BoxShape.circle),
                          child: Text(n, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF071735))),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(t, style: const TextStyle(fontSize: 14.5, height: 1.45, color: Colors.white))),
                      ],
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  newDevice ? l.mdmNoteNew : wireless ? l.mdmNoteWifi : l.mdmNoteOld,
                  style: const TextStyle(fontSize: 13, height: 1.4, color: Brand.sub),
                ),
                if (c != null) ...[
                  const SizedBox(height: 16),
                  const Divider(color: Brand.line, height: 1),
                  const SizedBox(height: 14),
                  Text(l.mdmStep2Hdr, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Brand.gold, letterSpacing: 0.4)),
                  const SizedBox(height: 8),
                  Text(l.mdmStep2Body,
                      textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Brand.sub)),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Brand.gold,
                      side: const BorderSide(color: Brand.gold, width: 1.3),
                      minimumSize: const Size.fromHeight(46),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => showCustomerAppSteps(context, c),
                    icon: const Icon(Icons.qr_code_2_rounded, size: 20),
                    label: Text(l.mdmShowAppQr, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          GoldButton(label: l.mdmCheckSetup, icon: Icons.verified_outlined, busy: checking, onPressed: c == null ? null : _check),
          const SizedBox(height: 10),
          TextButton(
            onPressed: c == null ? null : () => _finish(c),
            child: Text(l.mdmSetupLater, style: const TextStyle(color: Brand.sub, fontSize: 15)),
          ),
          if (qr.startsWith('http'))
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: qr));
                brandSnack(context, l.mdmLinkCopied);
              },
              icon: const Icon(Icons.copy_rounded, size: 18, color: Brand.sub),
              label: Text(l.mdmCopyLink, style: const TextStyle(color: Brand.sub, fontSize: 14)),
            ),
        ],
      ),
    );
  }

}

/// New device / Running device segmented toggle.
class _MethodToggle extends StatelessWidget {
  const _MethodToggle({required this.method, required this.onChanged});

  final SetupMethod method;
  final ValueChanged<SetupMethod> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget seg(SetupMethod m, String label, IconData icon) {
      final on = method == m;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(m),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              gradient: on ? Brand.goldGradient : null,
              color: on ? null : const Color(0x14FFFFFF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 17, color: on ? const Color(0xFF071735) : Brand.sub),
                const SizedBox(width: 6),
                Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: on ? const Color(0xFF071735) : Brand.sub)),
              ],
            ),
          ),
        ),
      );
    }

    final l = AppLocalizations.of(context);
    return Row(
      children: [
        seg(SetupMethod.newDevice, l.qrNewDevice, Icons.phone_android_rounded),
        const SizedBox(width: 8),
        seg(SetupMethod.runningDevice, l.qrRunningDevice, Icons.smartphone_rounded),
      ],
    );
  }
}

/// Running device: Normal QR vs Wireless sub-toggle.
class _RunningModeToggle extends StatelessWidget {
  const _RunningModeToggle({required this.wireless, required this.onChanged});

  final bool wireless;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget seg(bool w, String label, IconData icon) {
      final on = wireless == w;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(w),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(
              color: on ? const Color(0x33E7B43B) : const Color(0x0DFFFFFF),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: on ? Brand.gold : Brand.borderSoft, width: 1.2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 15, color: on ? Brand.gold : Brand.sub),
                const SizedBox(width: 6),
                Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: on ? Brand.gold : Brand.sub)),
              ],
            ),
          ),
        ),
      );
    }

    final l = AppLocalizations.of(context);
    return Row(
      children: [
        seg(false, l.mdmOldMethod, Icons.qr_code_rounded),
        const SizedBox(width: 8),
        seg(true, l.mdmWifiActivation, Icons.wifi_rounded),
      ],
    );
  }
}

/// The server sends either a link to a QR image, or the provisioning text to draw as a QR.
/// [forceEncode] draws the string itself as a QR even when it is an http link — used for the
/// running-device DPC apk URL (#8), which must become a scannable QR, not be fetched as an image.
class _QrView extends StatelessWidget {
  const _QrView({required this.data, this.forceEncode = false});

  final String data;
  final bool forceEncode;

  @override
  Widget build(BuildContext context) {
    final looksLikeImage = !forceEncode && data.startsWith('http') && !data.trimLeft().startsWith('{');
    if (!looksLikeImage) return QrImageView(data: data, size: 250, backgroundColor: Colors.white);
    return Image.network(
      data,
      width: 250,
      height: 250,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, p) =>
          p == null ? child : const SizedBox(width: 250, height: 250, child: Center(child: CircularProgressIndicator(color: Color(0xFF0B1F44)))),
      errorBuilder: (_, __, ___) => QrImageView(data: data, size: 250, backgroundColor: Colors.white),
    );
  }
}
