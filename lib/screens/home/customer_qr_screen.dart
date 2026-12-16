import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/brand.dart';

/// Customer QR (bottom tab): the two generic MDM enrollment QRs — New device and Running device.
/// No customer selection; the partner MDM uses the same QRs for all of the retailer's devices.
class CustomerQrScreen extends StatelessWidget {
  const CustomerQrScreen({super.key, this.asTab = false});

  final bool asTab;

  @override
  Widget build(BuildContext context) {
    return BrandScaffold(
      title: AppLocalizations.of(context).qrScreenTitle,
      inShell: asTab,
      showBack: !asTab,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
        children: const [MdmQrEntry()],
      ),
    );
  }
}

/// MDM enrollment QR — the two generic QRs (New device / Running device) that work for any phone.
/// No customer selection needed; the partner MDM uses the same QRs for all of the retailer's devices.
class MdmQrEntry extends StatefulWidget {
  const MdmQrEntry({super.key});

  @override
  State<MdmQrEntry> createState() => _MdmQrEntryState();
}

class _MdmQrEntryState extends State<MdmQrEntry> {
  bool running = false; // false = New device, true = Running device
  ({String? dpc, String? appDownload, String? appUrl, String? serviceApp, String? running, String? wireless})? qrs;

  /// The locker APK the WiFi / running flow installs. Used to build the download QR on-device so
  /// it always shows, even if the backend's hosted QR image is missing or can't load.
  static const _lockerApk = 'https://apirenewjss.com/apk/primelocker.apk';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final q = await store.fetchEnrollmentQrs();
    if (mounted) setState(() { qrs = q; loading = false; });
  }

  void _fullscreen(String data, {bool asQr = false}) {
    final l = AppLocalizations.of(context);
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
              SizedBox(width: 320, height: 320, child: _GenericQr(data: data, forceQr: asQr)),
              const SizedBox(height: 16),
              Text(l.qrFsInstruction,
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Color(0xFF5B6B82))),
              const SizedBox(height: 8),
              Text(l.qrTapClose, style: const TextStyle(fontSize: 12.5, color: Color(0xFF9AA6BA))),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // New-device Step 1 is the REAL device-owner enrolment QR (qr_test_dpc), scanned on the
    // factory-reset welcome screen after the 7-tap. Fall back to the legacy service-app QR only
    // if the backend hasn't published the DPC QR yet.
    final newQr = qrs?.dpc ?? qrs?.serviceApp;
    final runQr = qrs?.running;
    // WiFi / running flow installs the SAME Prime Locker app. We build the download QR on-device
    // from the APK link so it ALWAYS shows (the backend's hosted QR image was often missing). If
    // the backend sent an explicit app URL we use it; otherwise the known locker APK.
    final wifiAppUrl = qrs?.appUrl ?? _lockerApk;
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // New / Running selector.
        GoldCard(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(gradient: Brand.goldGradient, borderRadius: BorderRadius.circular(999)),
                    child: Text(l.qrMdmSetup, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.8, color: Color(0xFF071735))),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(l.qrPhoneSetup, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: Colors.white))),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _Seg(label: l.qrNewDevice, icon: Icons.phone_android_rounded, on: !running, onTap: () => setState(() => running = false))),
                  const SizedBox(width: 8),
                  Expanded(child: _Seg(label: l.qrRunningDevice, icon: Icons.smartphone_rounded, on: running, onTap: () => setState(() => running = true))),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Both steps shown on one screen, no going back.
        if (loading)
          const Padding(padding: EdgeInsets.symmetric(vertical: 44), child: Center(child: CircularProgressIndicator(color: Brand.gold)))
        else if (!running) ...[
          _QrStepCard(
            badge: l.step1,
            title: l.qrMdmEnrollment,
            qr: newQr,
            note: l.qrNewNote,
            emptyNote: l.qrMdmEmpty,
            onTapQr: _fullscreen,
          ),
          const SizedBox(height: 12),
          _CustomerQrStepCard(badge: l.step2, title: l.qrScreenTitle),
        ] else ...[
          _QrStepCard(
            badge: l.step1,
            title: l.qrDownloadCustApp,
            encodeUrl: wifiAppUrl,
            note: l.qrRunNote,
            emptyNote: l.qrAppDlEmpty,
            onTapQr: _fullscreen,
          ),
          const SizedBox(height: 12),
          _QrStepCard(
            badge: l.qrStep2Wifi,
            title: l.qrWirelessActivation,
            qr: runQr, // qr_running_device (QR-3) — the real MDM activation QR, same as the panel
            note: l.qrWifiNote,
            emptyNote: l.qrWifiEmpty,
            onTapQr: _fullscreen,
          ),
        ],
      ],
    );
  }
}

/// One labelled QR card (a numbered step, or a running-device method).
///
/// Pass EITHER [qr] — a hosted QR image URL or raw QR payload from the MDM provider — OR
/// [encodeUrl] — a link we turn into a QR on-device (used for the app-download QR so it always
/// renders without depending on a hosted image).
class _QrStepCard extends StatelessWidget {
  const _QrStepCard({required this.badge, required this.title, this.qr, this.encodeUrl, required this.note, required this.emptyNote, required this.onTapQr});

  final String badge;
  final String title;
  final String? qr;
  final String? encodeUrl;
  final String note;
  final String emptyNote;
  final void Function(String, {bool asQr}) onTapQr;

  @override
  Widget build(BuildContext context) {
    final useEncode = (qr == null || qr!.isEmpty) && encodeUrl != null && encodeUrl!.isNotEmpty;
    final data = (qr != null && qr!.isNotEmpty) ? qr : (useEncode ? encodeUrl : null);
    final has = data != null;
    return GoldCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(gradient: Brand.goldGradient, borderRadius: BorderRadius.circular(999)),
                child: Text(badge, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: Color(0xFF071735))),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: Colors.white))),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: has
                ? GestureDetector(
                    onTap: () => onTapQr(data!, asQr: useEncode),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: _GenericQr(data: data!, forceQr: useEncode),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(emptyNote, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13.5, color: Brand.sub)),
                  ),
          ),
          if (has) ...[
            const SizedBox(height: 8),
            Text(AppLocalizations.of(context).qrTapEnlarge,
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Brand.sub)),
          ],
          const SizedBox(height: 12),
          Text(note, style: const TextStyle(fontSize: 13, height: 1.45, color: Brand.sub)),
        ],
      ),
    );
  }
}

/// Step 2 for a new device: the generic customer-app download QR (no customer needed).
class _CustomerQrStepCard extends StatefulWidget {
  const _CustomerQrStepCard({required this.badge, required this.title});

  final String badge;
  final String title;

  @override
  State<_CustomerQrStepCard> createState() => _CustomerQrStepCardState();
}

class _CustomerQrStepCardState extends State<_CustomerQrStepCard> {
  late final Future<String> link = store.customerAppLink();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GoldCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(gradient: Brand.goldGradient, borderRadius: BorderRadius.circular(999)),
                child: Text(widget.badge, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: Color(0xFF071735))),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(widget.title, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: Colors.white))),
            ],
          ),
          const SizedBox(height: 8),
          Text(l.qrCustIntro,
              style: const TextStyle(fontSize: 13.5, height: 1.45, color: Brand.sub)),
          const SizedBox(height: 12),
          Center(
            child: FutureBuilder<String>(
              future: link,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const SizedBox(height: 220, child: Center(child: CircularProgressIndicator(color: Brand.gold)));
                }
                if (snap.hasError || (snap.data ?? '').isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(snap.error?.toString() ?? l.qrLinkNotSetup,
                        textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Brand.gold)),
                  );
                }
                final url = snap.data!;
                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: QrImageView(data: url, size: 210, backgroundColor: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: url));
                        brandSnack(context, l.qrLinkCopied);
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18, color: Brand.sub),
                      label: Text(l.qrCopyLink, style: const TextStyle(color: Brand.sub, fontSize: 14)),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// New / Running segment button.
class _Seg extends StatelessWidget {
  const _Seg({required this.label, required this.icon, required this.on, required this.onTap});

  final String label;
  final IconData icon;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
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
    );
  }
}

/// Renders a QR from a link-to-image or raw provisioning text.
class _GenericQr extends StatelessWidget {
  const _GenericQr({required this.data, this.forceQr = false});

  final String data;

  /// When true, always render [data] as a QR generated on-device, even if it's an http URL.
  /// Used for the app-download link so it never tries (and fails) to load as a remote image.
  final bool forceQr;

  @override
  Widget build(BuildContext context) {
    final isImage = !forceQr && data.startsWith('http') && !data.trimLeft().startsWith('{');
    if (!isImage) return QrImageView(data: data, size: 240, backgroundColor: Colors.white);
    return Image.network(
      data,
      width: 240,
      height: 240,
      fit: BoxFit.contain,
      loadingBuilder: (c, child, p) => p == null ? child : const SizedBox(width: 240, height: 240, child: Center(child: CircularProgressIndicator(color: Color(0xFF0B1F44)))),
      // The MDM QR is an image; if it can't load, show an error — NEVER a QR of the image URL
      // (scanning that would not enrol the device).
      errorBuilder: (_, __, ___) => Container(
        width: 240,
        height: 240,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(16),
        child: Text(
          AppLocalizations.of(context).qrImgLoadFail,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: Color(0xFF5B6B82)),
        ),
      ),
    );
  }
}

/// Popup right after onboarding a customer: the same two steps, with this customer's login.
Future<void> showCustomerAppSteps(BuildContext context, Customer customer) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF071735),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.92),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Brand.borderSoft, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 12),
              Text('${AppLocalizations.of(ctx).qrGivePrefix}${customer.firstName}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 12),
              CustomerAppSteps(customer: customer),
              const SizedBox(height: 12),
              GoldButton(label: AppLocalizations.of(ctx).actionDone, onPressed: () => Navigator.of(ctx).pop()),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Step 1 (download QR) and Step 2 (sign-in details). With [customer], Step 2 shows their
/// exact Customer ID; without it, a picker lets the retailer choose.
class CustomerAppSteps extends StatefulWidget {
  const CustomerAppSteps({super.key, this.customer});

  final Customer? customer;

  @override
  State<CustomerAppSteps> createState() => _CustomerAppStepsState();
}

class _CustomerAppStepsState extends State<CustomerAppSteps> {
  late final Future<String> link = store.customerAppLink();
  Customer? picked;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = widget.customer ?? picked;
    final customerId = c == null ? '' : (c.customerCode.isNotEmpty ? c.customerCode : 'PR-${c.id.padLeft(4, '0')}');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StepCard(
          step: 1,
          title: l.qrDownloadCustApp,
          text: l.qrStep1AskScan,
          child: FutureBuilder<String>(
            future: link,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const SizedBox(height: 220, child: Center(child: CircularProgressIndicator(color: Brand.gold)));
              }
              if (snap.hasError || (snap.data ?? '').isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    snap.error?.toString() ?? l.qrLinkNotSetup,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: Brand.gold),
                  ),
                );
              }
              final url = snap.data!;
              return Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                    child: QrImageView(data: url, size: 210, backgroundColor: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: url));
                      brandSnack(context, l.qrLinkCopied);
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18, color: Brand.sub),
                    label: Text(l.qrCopyLink, style: const TextStyle(color: Brand.sub, fontSize: 14)),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        _StepCard(
          step: 2,
          title: l.qrSignIn,
          text: l.qrSignInText,
          child: const SizedBox.shrink(),
        ),
      ],
    );
  }

  static String _ten(String phone) {
    final d = digitsOf(phone);
    return d.length > 10 ? d.substring(d.length - 10) : d;
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.step, required this.title, required this.text, required this.child});

  final int step;
  final String title;
  final String text;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GoldCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(gradient: Brand.goldGradient, borderRadius: BorderRadius.circular(999)),
                child: Text('${AppLocalizations.of(context).qrStepPrefix}$step', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.8, color: Color(0xFF071735))),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: Colors.white))),
            ],
          ),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(fontSize: 13.5, height: 1.45, color: Brand.sub)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _Login extends StatelessWidget {
  const _Login({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: const Color(0x14FFFFFF), borderRadius: BorderRadius.circular(12), border: Border.all(color: Brand.borderSoft)),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontSize: 13.5, color: Brand.sub)),
          const SizedBox(width: 12),
          Expanded(
            child: SelectableText(value, textAlign: TextAlign.right, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
