import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/routes.dart';
import '../../l10n/app_localizations.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/live_mapper.dart';
import '../../widgets/brand.dart';
import '../../widgets/capture.dart';
import '../home/customer_qr_screen.dart' show showCustomerAppSteps;
import '../../widgets/sheets.dart';

/// Add Customer (client reference design): name, mobile, alternative number, finance company,
/// IMEI 1 & 2 with barcode scan, lock type, signature and photo. Saving enrols the phone through
/// the backend (POST /customers/enroll/) and uses one enrolment key.
///
/// Lock type: RocketPay DLC for models on RocketPay's approved list (no reset), or Partner MDM
/// (6-tap QR on a new or factory-reset phone) for everything else. MDM also takes the EMI plan.
class NewCustomerScreen extends StatefulWidget {
  const NewCustomerScreen({super.key, this.initialType});

  /// DLC, DPC (Partner MDM) or IOS. Null = ask first.
  final String? initialType;

  @override
  State<NewCustomerScreen> createState() => _NewCustomerScreenState();
}

class _NewCustomerScreenState extends State<NewCustomerScreen> {
  final name = TextEditingController();
  final mobile = TextEditingController();
  final alt = TextEditingController();
  // #1 — extra contact numbers beyond mobile + alternate (sent as additional_contacts).
  final List<TextEditingController> extraContacts = [];
  final imei1 = TextEditingController();
  final imei2 = TextEditingController();
  final serial = TextEditingController();
  final signature = SignatureController();
  String loan = 'NO_LOAN_CASH';

  /// MDM device setup chosen here: NEW (new / factory-reset, 7-tap QR) or RUNNING (QR / wireless).
  String deviceMode = 'NEW';

  /// DLC = RocketPay, DPC = Partner MDM (QR setup). Follows the IMEI check until the retailer picks.
  late String lockType = widget.initialType ?? 'DLC';
  late bool lockTypePicked = widget.initialType != null;

  /// The first step asks Android DLC / Android MDM / iPhone.
  late bool chosen = widget.initialType != null;
  String? photoPath;
  final errors = <String, String>{};
  bool saving = false;

  /// RocketPay approved-model check on IMEI 1: null = not checked yet.
  bool? approved;
  String? approvedText;
  bool checking = false;
  String _checkedFor = '';

  @override
  void initState() {
    super.initState();
    // Client request: show the available-keys popup BEFORE filling in the customer,
    // not only when Save is tapped. Runs when the type is already chosen (deep link).
    if (widget.initialType != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _precheckKeys());
    }
  }

  @override
  void dispose() {
    for (final c in [name, mobile, alt, imei1, imei2, serial]) {
      c.dispose();
    }
    for (final c in extraContacts) {
      c.dispose();
    }
    signature.dispose();
    super.dispose();
  }

  /// Checks the key balance for the chosen service and shows the zero-key popup up front.
  Future<void> _precheckKeys() async {
    if (!AppStore.live) return;
    final service = lockType == 'DPC' ? 'ANDROID_MDM' : lockType == 'IOS' ? 'IOS_LOCKER' : 'ANDROID_DLC';
    try {
      final bal = await store.checkKeyBalance(service);
      if (!mounted) return;
      if (bal['can_enroll'] != true) await showZeroKeyDialog(context, bal);
    } catch (_) {}
  }

  Future<void> _check(String value) async {
    if (lockType == 'IOS') return; // RocketPay's list is for Android phones only
    final d = digitsOf(value);
    if (d.length != 15) {
      _checkedFor = '';
      if (approved != null) setState(() => approved = null);
      return;
    }
    if (d == _checkedFor) return;
    _checkedFor = d;
    setState(() => checking = true);
    try {
      final (ok, text) = await store.checkImei(d);
      if (!mounted || digitsOf(imei1.text) != d) return;
      setState(() {
        approved = ok;
        approvedText = text;
        // Not on RocketPay's list → Partner MDM, unless the retailer already chose.
        if (!lockTypePicked) lockType = ok ? 'DLC' : 'DPC';
      });
    } catch (e) {
      if (mounted) setState(() { approved = null; approvedText = null; });
    } finally {
      if (mounted) setState(() => checking = false);
    }
  }

  Future<void> _scan(TextEditingController c, String title, {bool first = false}) async {
    final v = await scanImei(context, title: title);
    if (v == null || !mounted) return;
    setState(() {
      c.text = v;
      errors.remove(first ? 'imei1' : 'imei2');
    });
    if (first) _check(v);
  }

  Future<void> _photo() async {
    try {
      final x = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 70, maxWidth: 1200, preferredCameraDevice: CameraDevice.front);
      if (x != null && mounted) setState(() => photoPath = x.path);
    } catch (e) {
      if (mounted) brandSnack(context, AppLocalizations.of(context).ncCameraDenied, error: true);
    }
  }

  bool _validate() {
    final l = AppLocalizations.of(context);
    errors.clear();
    if (name.text.trim().length < 2) errors['name'] = l.ncErrName;
    if (!isIndianMobile(mobile.text)) errors['mobile'] = l.ncErrMobile;
    if (alt.text.trim().isNotEmpty && !isIndianMobile(alt.text)) errors['alt'] = l.ncErrAlt;
    if (alt.text.trim().isNotEmpty && digitsOf(alt.text) == digitsOf(mobile.text)) errors['alt'] = l.ncErrAltDup;
    for (final c in extraContacts) {
      if (c.text.trim().isNotEmpty && !isIndianMobile(c.text)) errors['extra'] = l.ncErrAlt;
    }
    // Manual entry is allowed: require 15 digits, but don't block on the checksum (retailers type
    // valid IMEIs that can fail the Luhn check). A soft hint is shown separately, not here.
    // Apple MDM now enrols iPhones by IMEI (validate_imei_pair), so IMEI 1 is required for every type.
    if (digitsOf(imei1.text).length != 15) errors['imei1'] = l.ncErrImei1;
    if (imei2.text.trim().isNotEmpty && digitsOf(imei2.text).length != 15) errors['imei2'] = l.ncErrImei2;
    if (imei2.text.trim().isNotEmpty && digitsOf(imei2.text) == digitsOf(imei1.text)) errors['imei2'] = l.ncErrImei2Dup;
    if (signature.isEmpty) errors['signature'] = l.ncErrSign;
    if (photoPath == null) errors['photo'] = l.ncErrPhoto;
    // EMI is no longer entered here — the retailer sets it up later in Customer Details → EMI Details.
    setState(() {});
    return errors.isEmpty;
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    if (!_validate()) {
      brandSnack(context, errors.values.first, error: true);
      return;
    }
    final mdm = lockType == 'DPC';
    final ios = lockType == 'IOS';
    if (lockType == 'DLC' && approved == false) {
      // RocketPay rejects keys for models whose catalogue state isn't APPROVED.
      brandSnack(context, approvedText ?? l.ncDlcRejected, error: true);
      return;
    }
    // #1 Zero key balance: block enrollment and show the premium popup when no keys are left.
    if (AppStore.live) {
      final service = lockType == 'DPC' ? 'ANDROID_MDM' : lockType == 'IOS' ? 'IOS_LOCKER' : 'ANDROID_DLC';
      try {
        final bal = await store.checkKeyBalance(service);
        if (!mounted) return;
        if (bal['can_enroll'] != true) {
          await showZeroKeyDialog(context, bal);
          return;
        }
      } catch (_) {
        // If the check itself fails, let the save proceed; the server still blocks with ZERO_KEY_BALANCE.
      }
    }
    // A wrong IMEI can't be fixed once the phone connects: DLC installs itself and the key can
    // only be released, never deleted or re-enrolled. Make the retailer check it.
    final i1 = digitsOf(imei1.text);
    final i2 = digitsOf(imei2.text);
    final sure = await confirmSheet(
      context,
      title: l.ncConfirmImeiTitle,
      message: l.ncConfirmImeiMsg
          .replaceAll('%i1%', i1)
          .replaceAll('%i2%', i2.isEmpty ? l.ncSingleSim : i2)
          .replaceAll('%tail%', ios ? l.ncImeiTailIos : mdm ? l.ncImeiTailMdm : l.ncImeiTailDlc),
      confirmLabel: l.ncImeiOk,
    );
    if (!sure || !mounted) return;
    setState(() => saving = true);
    try {
      final sig = await signature.toPngFile();
      final c = await store.addCustomer(
        name: name.text,
        mobile: mobile.text,
        altMobile: alt.text,
        additionalContacts: extraContacts.map((c) => c.text).toList(),
        imei1: imei1.text,
        imei2: imei2.text,
        serialNumber: serial.text,
        loanProvider: loan,
        photoPath: photoPath,
        signaturePath: sig,
        mdmType: lockType,
        // EMI is set up later in Customer Details → EMI Details, not at enrollment.
        emiPrice: null,
        emiDown: 0,
        emiMonths: null,
        emiFirstDue: null,
      );
      if (!mounted) return;
      if (mdm) {
        brandSnack(context, l.ncAddedMdm.replaceAll('%name%', c.firstName));
        Navigator.of(context).pushReplacementNamed(Routes.mdmSetup, arguments: {'id': c.id, 'mode': deviceMode});
      } else {
        brandSnack(context, ios
            ? l.ncAddedIos.replaceAll('%name%', c.firstName)
            : l.ncAddedAndroid.replaceAll('%name%', c.firstName).replaceAll('%dlc%', c.device.viaRocketPay ? l.ncWithDlc : ''));
        // Client request: right after onboarding, show the customer app QR (Step 1 / Step 2).
        await showCustomerAppSteps(context, c);
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed(Routes.customer, arguments: c.id);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => saving = false);
      // Backstop: the server blocks a 0-key enrollment too — show the same premium popup.
      final msg = e.toString();
      if (msg.toUpperCase().contains('ZERO_KEY') || msg.toLowerCase().contains('any available keys for this service')) {
        final service = lockType == 'DPC' ? 'ANDROID_MDM' : lockType == 'IOS' ? 'IOS_LOCKER' : 'ANDROID_DLC';
        await showZeroKeyDialog(context, {'service': _serviceLabel(service), 'available_balance': 0, 'message': AppStore.zeroKeyMessage});
      } else {
        brandSnack(context, msg, error: true);
      }
    }
  }

  String _serviceLabel(String code) => switch (code) {
        'ANDROID_MDM' => 'Android MDM',
        'ANDROID_DLC' => 'Android DLC Locker',
        'IOS_LOCKER' => 'iOS Locker',
        _ => code,
      };

  void _setType(String t) {
    setState(() {
      lockType = t;
      lockTypePicked = true;
      chosen = true;
      if (t != 'DPC') errors.remove('emi');
    });
    if (t == 'DLC') {
      _checkedFor = '';
      _check(imei1.text);
    }
    _precheckKeys();
  }

  Widget _chooser() {
    Widget option(String type, IconData icon, String title, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => _setType(type),
              child: Ink(
                padding: const EdgeInsets.fromLTRB(14, 16, 10, 16),
                decoration: BoxDecoration(
                  gradient: Brand.cardGradient,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Brand.borderSoft, width: 1.2),
                ),
                child: Row(
                  children: [
                    GoldIconBox(icon, size: 54),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                          const SizedBox(height: 4),
                          Text(text, style: const TextStyle(fontSize: 13.5, height: 1.4, color: Brand.sub)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Brand.gold, size: 28),
                  ],
                ),
              ),
            ),
          ),
        );
    final l = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
          child: Text(l.ncChooserTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
        ),
        option('DLC', Icons.verified_user_rounded, l.ncOptDlcTitle, l.ncOptDlcDesc),
        option('DPC', Icons.qr_code_2_rounded, l.ncOptMdmTitle, l.ncOptMdmDesc),
        option('IOS', Icons.phone_iphone_rounded, l.ncOptIosTitle, l.ncOptIosDesc),
        if (store.keysLeft <= 3 && AppStore.live)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              store.keysLeft == 0 ? l.ncNoKeysChooser : (store.keysLeft == 1 ? l.ncKeysLeftOne : l.ncKeysLeftMany).replaceAll('%n%', '${store.keysLeft}'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Brand.gold),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (!chosen) return BrandScaffold(title: l.homeAddCustomer, body: _chooser());
    return BrandScaffold(
      title: l.homeAddCustomer,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 18, offset: Offset(0, 8))]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Row(
                  icon: Icons.person_rounded,
                  label: l.ncLabelName,
                  error: errors['name'],
                  child: _Input(controller: name, hint: l.ncHintName, caps: TextCapitalization.words, onChanged: (_) => setState(() => errors.remove('name'))),
                ),
                _Row(
                  icon: Icons.call_rounded,
                  label: l.ncLabelMobile,
                  error: errors['mobile'],
                  child: _Input(controller: mobile, hint: l.ncHintMobile, phone: true, onChanged: (_) => setState(() => errors.remove('mobile'))),
                ),
                _Row(
                  icon: Icons.smartphone_rounded,
                  label: l.ncLabelAlt,
                  error: errors['alt'],
                  child: _Input(controller: alt, hint: l.ncHintAlt, phone: true, onChanged: (_) => setState(() => errors.remove('alt'))),
                ),
                // #1 — any number of extra contact numbers (sent as additional_contacts).
                ...List.generate(extraContacts.length, (i) {
                  return _Row(
                    icon: Icons.add_ic_call_rounded,
                    label: l.ncLabelExtra,
                    child: Row(
                      children: [
                        Expanded(child: _Input(controller: extraContacts[i], hint: l.ncHintExtra, phone: true, onChanged: (_) => setState(() => errors.remove('extra')))),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: Brand.red),
                          onPressed: () => setState(() => extraContacts.removeAt(i).dispose()),
                        ),
                      ],
                    ),
                  );
                }),
                if (errors['extra'] != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 16, bottom: 6),
                    child: Text(errors['extra']!, style: const TextStyle(color: Brand.red, fontSize: 12)),
                  ),
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => setState(() => extraContacts.add(TextEditingController())),
                      icon: const Icon(Icons.add_rounded, size: 18, color: Brand.gold),
                      label: Text(l.ncAddContact, style: const TextStyle(color: Brand.gold)),
                    ),
                  ),
                ),
                _Row(
                  icon: Icons.account_balance_rounded,
                  label: l.ncLabelLoan,
                  child: _Dropdown(value: loan, onChanged: (v) => setState(() => loan = v)),
                ),
                // iPhones now enrol by IMEI too (Apple MDM validates it); serial is an optional extra.
                if (lockType == 'IOS') ...[
                  _Row(
                    icon: Icons.qr_code_scanner_rounded,
                    label: l.ncLabelImei1,
                    error: errors['imei1'],
                    child: Row(
                      children: [
                        Expanded(child: _Input(controller: imei1, hint: l.ncHintImei1, digits: 15, onChanged: (_) => setState(() => errors.remove('imei1')))),
                        const SizedBox(width: 10),
                        _ScanButton(label: l.ncScanImei1, onTap: () => _scan(imei1, l.ncScanImei1, first: true)),
                      ],
                    ),
                  ),
                  _Row(
                    icon: Icons.tag_rounded,
                    label: l.ncSerialOptional,
                    note: l.ncNoteSerial,
                    child: _Input(controller: serial, hint: l.ncHintSerial, caps: TextCapitalization.characters, onChanged: (_) => setState(() => errors.remove('serial'))),
                  ),
                ]
                else ...[
                  _Row(
                    icon: Icons.qr_code_scanner_rounded,
                    label: l.ncLabelImei1,
                    error: errors['imei1'],
                    note: lockType != 'DLC'
                        ? null
                        : checking
                            ? l.ncCheckingDlc
                            : approved == null
                                ? null
                                : approvedText,
                    noteOk: approved,
                    child: Row(
                      children: [
                        Expanded(child: _Input(controller: imei1, hint: l.ncHintImei1, digits: 15, onChanged: (v) { setState(() => errors.remove('imei1')); _check(v); })),
                        const SizedBox(width: 10),
                        _ScanButton(label: l.ncScanImei1, onTap: () => _scan(imei1, l.ncScanImei1, first: true)),
                      ],
                    ),
                  ),
                  _Row(
                    icon: Icons.qr_code_scanner_rounded,
                    label: l.ncLabelImei2,
                    error: errors['imei2'],
                    child: Row(
                      children: [
                        Expanded(child: _Input(controller: imei2, hint: l.ncHintImei2, digits: 15, onChanged: (_) => setState(() => errors.remove('imei2')))),
                        const SizedBox(width: 10),
                        _ScanButton(label: l.ncScanImei2, onTap: () => _scan(imei2, l.ncScanImei2)),
                      ],
                    ),
                  ),
                ],
                // Lock type is already chosen on the first step. For MDM, pick how the phone is set up.
                if (lockType == 'DPC')
                  _Row(
                    icon: Icons.phonelink_setup_rounded,
                    label: l.ncLabelDeviceSetup,
                    note: deviceMode == 'NEW'
                        ? l.ncDevNewNote
                        : l.ncDevRunningNote,
                    child: Row(
                      children: [
                        Expanded(child: _Choice(label: l.ncDevNew, selected: deviceMode == 'NEW', onTap: () => setState(() => deviceMode = 'NEW'))),
                        const SizedBox(width: 8),
                        Expanded(child: _Choice(label: l.ncDevRunning, selected: deviceMode == 'RUNNING', onTap: () => setState(() => deviceMode = 'RUNNING'))),
                      ],
                    ),
                  ),
                if (lockType == 'DPC')
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0x14FFFFFF), borderRadius: BorderRadius.circular(12), border: Border.all(color: Brand.borderSoft)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline_rounded, size: 18, color: Brand.sub),
                        const SizedBox(width: 8),
                        Expanded(child: Text(l.ncEmiLaterNote, style: const TextStyle(fontSize: 13, height: 1.4, color: Brand.sub))),
                      ],
                    ),
                  ),
                _Row(
                  icon: Icons.edit_outlined,
                  label: l.ncLabelSign,
                  error: errors['signature'],
                  child: Listener(
                    onPointerDown: (_) { if (errors.containsKey('signature')) setState(() => errors.remove('signature')); },
                    child: SignaturePad(controller: signature),
                  ),
                ),
                _Row(
                  icon: Icons.photo_camera_outlined,
                  label: l.ncLabelPhoto,
                  error: errors['photo'],
                  last: true,
                  child: _PhotoBox(path: photoPath, onTap: _photo),
                ),
                const SizedBox(height: 18),
                GoldButton(label: l.ncSave, icon: Icons.save_outlined, busy: saving, onPressed: _save),
                if (store.keysLeft <= 3 && AppStore.live) ...[
                  const SizedBox(height: 10),
                  Text(
                    store.keysLeft == 0 ? l.ncNoKeysSave : (store.keysLeft == 1 ? l.ncKeysLeftOne : l.ncKeysLeftMany).replaceAll('%n%', '${store.keysLeft}'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: Color(0xFFA87912)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.child, this.error, this.note, this.noteOk, this.last = false});

  final IconData icon;
  final String label;
  final Widget child;
  final String? error;
  final String? note;
  final bool? noteOk;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 2),
          GoldIconBox(icon, size: 52),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF0B1F44))),
                const SizedBox(height: 8),
                child,
                if (error != null) ...[
                  const SizedBox(height: 5),
                  Text(error!, style: const TextStyle(fontSize: 12.5, color: Color(0xFFD93A3F))),
                ] else if (note != null) ...[
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(noteOk == true ? Icons.verified_rounded : noteOk == false ? Icons.error_outline_rounded : Icons.hourglass_top_rounded,
                          size: 15, color: noteOk == true ? const Color(0xFF12A36B) : noteOk == false ? const Color(0xFFA87912) : const Color(0xFF5B6B82)),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(note!,
                            style: TextStyle(fontSize: 12.5, color: noteOk == true ? const Color(0xFF12A36B) : noteOk == false ? const Color(0xFFA87912) : const Color(0xFF5B6B82))),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration _decoration(String hint) => InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 15, color: Color(0xFF7B879B)),
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      counterText: '',
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFC9D2E0), width: 1.2)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF0B1F44), width: 1.6)),
    );

class _Input extends StatelessWidget {
  const _Input({required this.controller, required this.hint, this.phone = false, this.digits, this.caps = TextCapitalization.none, this.onChanged});

  final TextEditingController controller;
  final String hint;
  final bool phone;
  final int? digits;
  final TextCapitalization caps;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final numeric = phone || digits != null;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textCapitalization: caps,
      keyboardType: numeric ? TextInputType.number : TextInputType.name,
      maxLength: phone ? 10 : digits,
      inputFormatters: numeric ? [FilteringTextInputFormatter.digitsOnly] : null,
      style: const TextStyle(fontSize: 15.5, color: Color(0xFF07182E)),
      decoration: _decoration(hint),
    );
  }
}

class _Dropdown extends StatelessWidget {
  const _Dropdown({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: _decoration(AppLocalizations.of(context).ncSelect),
      style: const TextStyle(fontSize: 15.5, color: Color(0xFF07182E)),
      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF0B1F44)),
      items: [
        for (final e in LiveMapper.loanProviders.entries) DropdownMenuItem(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis)),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

/// Compact, icon-only scan button — a 48×48 square so the IMEI box stays wide enough
/// to show all 15 digits. The label is kept as a tooltip for accessibility.
class _ScanButton extends StatelessWidget {
  const _ScanButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Ink(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF13305E), Color(0xFF071735)]),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Brand.gold, width: 1.4),
            ),
            child: const Icon(Icons.qr_code_scanner_rounded, color: Brand.gold, size: 24),
          ),
        ),
      ),
    );
  }
}

class _PhotoBox extends StatelessWidget {
  const _PhotoBox({required this.path, required this.onTap});

  final String? path;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        height: path == null ? 96 : 150,
        decoration: BoxDecoration(color: const Color(0xFFF5F7FB), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFC9D2E0), width: 1.2)),
        child: path == null
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const GoldIconBox(Icons.photo_camera_rounded, size: 58),
                  const SizedBox(width: 16),
                  Text(AppLocalizations.of(context).ncCapturePhoto, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w500, color: Color(0xFF0B1F44))),
                ],
              )
            : Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(File(path!), width: 110, height: 130, fit: BoxFit.cover)),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppLocalizations.of(context).ncPhotoCaptured, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF0B1F44))),
                        const SizedBox(height: 4),
                        Text(AppLocalizations.of(context).ncTapRetake, style: const TextStyle(fontSize: 13, color: Color(0xFF5B6B82))),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Ink(
          height: 48,
          decoration: BoxDecoration(
            gradient: selected ? Brand.goldGradient : null,
            color: selected ? null : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? Brand.gold : const Color(0xFFC9D2E0), width: 1.4),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: selected ? const Color(0xFF071735) : const Color(0xFF0B1F44)),
            ),
          ),
        ),
      ),
    );
  }
}

/// #1 Zero key balance: premium warning shown when the retailer has no keys for the chosen service.
/// Takes the balance info map ({service, available_balance, message}).
Future<void> showZeroKeyDialog(BuildContext context, Map<String, dynamic> bal) {
  final l = AppLocalizations.of(context);
  final service = (bal['service'] ?? 'this service').toString();
  final balance = (bal['available_balance'] ?? 0).toString();
  final message = (bal['message'] ?? AppStore.zeroKeyMessage).toString();
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black54,
    builder: (ctx) => Dialog(
      backgroundColor: const Color(0xFF0B1F44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: const BorderSide(color: Brand.gold, width: 1.2)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(gradient: Brand.goldGradient, shape: BoxShape.circle),
              child: const Icon(Icons.vpn_key_rounded, color: Color(0xFF071735), size: 32),
            ),
            const SizedBox(height: 16),
            Text(l.ncZeroTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(color: const Color(0x14FFFFFF), borderRadius: BorderRadius.circular(999)),
              child: Text(l.ncZeroBadge.replaceAll('%service%', service).replaceAll('%balance%', balance), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Brand.gold)),
            ),
            const SizedBox(height: 14),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, height: 1.5, color: Brand.sub)),
            const SizedBox(height: 20),
            GoldButton(
              label: l.ncRequestKeys,
              icon: Icons.add_rounded,
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pushNamed(Routes.requestKeys);
              },
            ),
            const SizedBox(height: 8),
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l.ncClose, style: const TextStyle(color: Brand.sub, fontSize: 15))),
          ],
        ),
      ),
    ),
  );
}
