import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/launch.dart';
import '../../data/app_store.dart';
import '../../data/errors.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/brand.dart';

/// Retailer bank details + UPI e-Mandate. The retailer submits their bank account (verified via
/// Cashfree), then registers a UPI AutoPay mandate so the platform can collect from them.
class BankDetailsScreen extends StatefulWidget {
  const BankDetailsScreen({super.key});

  @override
  State<BankDetailsScreen> createState() => _BankDetailsScreenState();
}

class _BankDetailsScreenState extends State<BankDetailsScreen> {
  final holder = TextEditingController();
  final bankName = TextEditingController();
  final account = TextEditingController();
  final confirm = TextEditingController();
  final ifsc = TextEditingController();
  final upi = TextEditingController();
  final mobile = TextEditingController();

  bool loading = true;
  String? busy; // 'save' | 'verify' | 'mandate' | 'mstatus'
  Map<String, dynamic> data = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [holder, bankName, account, confirm, ifsc, upi, mobile]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final d = await store.getBankDetails();
      data = d;
      if (d['has_bank_details'] == true) {
        holder.text = (d['account_holder_name'] ?? '').toString();
        bankName.text = (d['bank_name'] ?? '').toString();
        ifsc.text = (d['ifsc_code'] ?? '').toString();
        upi.text = (d['upi_id'] ?? '').toString();
        mobile.text = (d['mobile_number'] ?? '').toString();
        // Account number is masked on read; leave the fields blank unless re-entering.
      }
    } catch (e) {
      if (mounted) brandSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  bool get _hasBank => data['has_bank_details'] == true;
  String get _verifyStatus => (data['verification_status'] ?? 'PENDING').toString().toUpperCase();
  String get _mandateStatus => (data['mandate_status'] ?? data['upi_mandate_status'] ?? 'PENDING').toString().toUpperCase();
  String? get _mandateUrl {
    final u = (data['mandate_auth_url'] ?? '').toString();
    return u.isEmpty ? null : u;
  }

  Future<void> _save() async {
    final acct = account.text.trim();
    final l = AppLocalizations.of(context);
    if (holder.text.trim().isEmpty || bankName.text.trim().isEmpty || acct.isEmpty || ifsc.text.trim().isEmpty || mobile.text.trim().isEmpty) {
      brandSnack(context, l.bankFillRequired, error: true);
      return;
    }
    if (acct != confirm.text.trim()) {
      brandSnack(context, l.bankNoMatch, error: true);
      return;
    }
    setState(() => busy = 'save');
    try {
      final r = await store.submitBankDetails(
        holder: holder.text,
        bankName: bankName.text,
        accountNumber: acct,
        confirmAccountNumber: confirm.text,
        ifsc: ifsc.text,
        upiId: upi.text,
        mobile: mobile.text,
        verifyNow: true,
      );
      account.clear();
      confirm.clear();
      if (!mounted) return;
      brandSnack(context, AppLocalizations.of(context).bankSaved);
      await _load();
      if (mounted) {
        // merge any extra fields the save returned (e.g. verification_status)
        setState(() => data = {...data, ...r, 'has_bank_details': true});
      }
    } on AppError catch (e) {
      if (mounted) brandSnack(context, e.message, error: true);
    } catch (e) {
      if (mounted) brandSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => busy = null);
    }
  }

  Future<void> _verify() async {
    setState(() => busy = 'verify');
    try {
      await store.verifyBank();
      await _load();
      if (mounted) brandSnack(context, AppLocalizations.of(context).bankVerifyRequested);
    } catch (e) {
      if (mounted) brandSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => busy = null);
    }
  }

  Future<void> _registerMandate() async {
    setState(() => busy = 'mandate');
    try {
      final url = await store.registerMandate();
      await _load();
      if (!mounted) return;
      if (url != null) {
        _showMandateLink(url);
      } else {
        brandSnack(context, 'Mandate started. Check the status in a moment.');
      }
    } on AppError catch (e) {
      if (mounted) brandSnack(context, e.message, error: true);
    } catch (e) {
      if (mounted) brandSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => busy = null);
    }
  }

  Future<void> _checkMandate() async {
    setState(() => busy = 'mstatus');
    try {
      final r = await store.checkMandateStatus();
      if (mounted) setState(() => data = {...data, ...r});
      await _load();
      if (mounted) brandSnack(context, 'Mandate status updated.');
    } catch (e) {
      if (mounted) brandSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => busy = null);
    }
  }

  void _showMandateLink(String url) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF071735),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Approve UPI AutoPay', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 6),
              const Text('Open the approval page and pick your UPI app — Google Pay, PhonePe, Paytm or BHIM — to approve AutoPay. Or scan the QR with your phone camera to open it on another device.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, color: Brand.sub)),
              const SizedBox(height: 16),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: QrImageView(data: url, size: 220, backgroundColor: Colors.white),
                ),
              ),
              const SizedBox(height: 14),
              GoldButton(label: 'Open approval page', icon: Icons.open_in_new_rounded, onPressed: () => openLink(ctx, url)),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Brand.gold, side: const BorderSide(color: Brand.borderSoft), minimumSize: const Size.fromHeight(46)),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: url));
                  brandSnack(ctx, 'Link copied');
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copy link'),
              ),
              const SizedBox(height: 12),
              const Text('After approving, come back here and tap “Check status”.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: Brand.sub)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BrandScaffold(
      title: AppLocalizations.of(context).acctBankDetails,
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Brand.gold))
          : RefreshIndicator(
              color: Brand.gold,
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 28),
                children: [
                  if (_hasBank) _statusCard(),
                  if (_hasBank) const SizedBox(height: 14),
                  _bankForm(),
                ],
              ),
            ),
    );
  }

  Widget _statusCard() {
    final l = AppLocalizations.of(context);
    final (vLabel, vColor) = switch (_verifyStatus) {
      'VERIFIED' => (l.bankVerified, Brand.green),
      'FAILED' => (l.cdFailed, const Color(0xFFD93A3F)),
      _ => (l.bankPending, Brand.amber),
    };
    return GoldCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.bankVerification, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: Colors.white))),
              StatusPill(label: vLabel, color: vColor),
            ],
          ),
          const SizedBox(height: 8),
          InfoLine(icon: Icons.account_balance_rounded, label: l.bankLabel, value: (data['bank_name'] ?? '—').toString()),
          InfoLine(icon: Icons.numbers_rounded, label: l.bankAccount, value: (data['account_number_masked'] ?? '—').toString(), mono: true),
          InfoLine(icon: Icons.account_balance_wallet_outlined, label: l.bankUpi, value: (data['upi_id_masked'] ?? data['upi_id'] ?? '—').toString(), last: true),
          if (_verifyStatus != 'VERIFIED') ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: Brand.gold, side: const BorderSide(color: Brand.gold, width: 1.3), minimumSize: const Size.fromHeight(44)),
              onPressed: busy == 'verify' ? null : _verify,
              icon: const Icon(Icons.verified_outlined, size: 18),
              label: Text(busy == 'verify' ? l.bankVerifying : l.bankRerunVerification),
            ),
          ],
        ],
      ),
    );
  }

  Widget _bankForm() {
    final l = AppLocalizations.of(context);
    return GoldCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_hasBank ? l.bankUpdateDetails : l.bankAddDetails, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 4),
          Text(l.bankFormSub, style: const TextStyle(fontSize: 12.5, color: Brand.sub)),
          const SizedBox(height: 12),
          _field(l.bankHolderName, holder),
          _field(l.bankNameLabel, bankName),
          _field(l.bankAccountNumber, account, digitsOnly: true, hint: _hasBank ? l.bankReenterToChange : null),
          _field(l.bankConfirmAccount, confirm, digitsOnly: true),
          _field(l.bankIfsc, ifsc, caps: true, hint: l.bankIfscHint),
          _field(l.bankUpiOptional, upi, hint: l.bankUpiHint),
          _field(l.cdMobileNumber, mobile, digitsOnly: true),
          const SizedBox(height: 6),
          GoldButton(label: _hasBank ? l.cdSaveChanges : l.bankSaveDetails, icon: Icons.save_outlined, busy: busy == 'save', onPressed: _save),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController c, {bool digitsOnly = false, bool caps = false, String? hint}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        keyboardType: digitsOnly ? TextInputType.number : TextInputType.text,
        textCapitalization: caps ? TextCapitalization.characters : TextCapitalization.words,
        inputFormatters: digitsOnly ? [FilteringTextInputFormatter.digitsOnly] : null,
        style: const TextStyle(fontSize: 15.5, color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: const TextStyle(color: Brand.sub),
          hintStyle: const TextStyle(color: Brand.sub),
          filled: true,
          fillColor: const Color(0x14FFFFFF),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Brand.borderSoft)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Brand.borderSoft)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Brand.gold)),
        ),
      ),
    );
  }

  Widget _mandateCard() {
    final (mLabel, mColor) = switch (_mandateStatus) {
      'COMPLETED' => ('Active', Brand.green),
      'FAILED' => ('Failed', const Color(0xFFD93A3F)),
      _ => ('Pending', Brand.amber),
    };
    final verified = _verifyStatus == 'VERIFIED';
    final active = _mandateStatus == 'COMPLETED';
    return GoldCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.autorenew_rounded, color: Brand.gold, size: 20),
              const SizedBox(width: 8),
              const Expanded(child: Text('UPI e-Mandate', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white))),
              if (_hasBank) StatusPill(label: mLabel, color: mColor),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            active
                ? 'UPI AutoPay is active.${data['mandate_reference_id'] != null ? '\nRef ${data['mandate_reference_id']}' : ''}'
                : !_hasBank
                    ? 'Add your bank details first.'
                    : !verified
                        ? 'Your bank must be verified before you can set up the mandate.'
                        : 'Register a UPI AutoPay mandate, then approve it on the Cashfree page with any UPI app (Google Pay, PhonePe, Paytm, BHIM).',
            style: const TextStyle(fontSize: 13.5, height: 1.4, color: Brand.sub),
          ),
          const SizedBox(height: 10),
          if (active)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: Brand.gold, side: const BorderSide(color: Brand.borderSoft), minimumSize: const Size.fromHeight(44)),
              onPressed: busy == 'mstatus' ? null : _checkMandate,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Refresh status'),
            )
          else ...[
            GoldButton(
              label: 'Register UPI Mandate',
              icon: Icons.add_link_rounded,
              busy: busy == 'mandate',
              onPressed: (_hasBank && verified) ? _registerMandate : null,
            ),
            if (_mandateUrl != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(foregroundColor: Brand.gold, side: const BorderSide(color: Brand.borderSoft), minimumSize: const Size.fromHeight(44)),
                      onPressed: () => _showMandateLink(_mandateUrl!),
                      icon: const Icon(Icons.qr_code_rounded, size: 18),
                      label: const Text('Show link'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(foregroundColor: Brand.gold, side: const BorderSide(color: Brand.borderSoft), minimumSize: const Size.fromHeight(44)),
                      onPressed: busy == 'mstatus' ? null : _checkMandate,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Check status'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
