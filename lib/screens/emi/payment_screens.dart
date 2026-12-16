import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../l10n/app_localizations.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../widgets/fields.dart';
import '../../widgets/ui.dart';

// =====================================================================
// R-18 · Record payment
// =====================================================================

class RecordPaymentScreen extends StatefulWidget {
  const RecordPaymentScreen({super.key, required this.customerId});

  final String customerId;

  @override
  State<RecordPaymentScreen> createState() => _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends State<RecordPaymentScreen> {
  late final Customer c = store.customer(widget.customerId);
  late final due = store.dueNow(c);
  late final amount = TextEditingController(text: '${due.amount}');
  final reference = TextEditingController();
  String mode = 'Cash';
  bool unlock = true;
  bool sendReceipt = true;
  bool busy = false;
  String? amountError;
  String? refError;
  String? formError;

  @override
  void dispose() {
    amount.dispose();
    reference.dispose();
    super.dispose();
  }

  int get value => parseAmount(amount.text) ?? 0;

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    String? a;
    String? r;
    if (value <= 0) a = l.payErrAmount;
    if (mode == 'UPI' && !RegExp(r'^\d{12}$').hasMatch(reference.text.trim())) r = l.payErrUtr;
    if (mode == 'Card' && reference.text.trim().length < 4) r = l.payErrCard;
    setState(() {
      amountError = a;
      refError = r;
      formError = null;
    });
    if (a != null || r != null) return;

    setState(() => busy = true);
    try {
      final p = await store.recordPayment(
        c,
        amount: value,
        mode: mode,
        reference: mode == 'Cash' ? null : reference.text.trim(),
        unlock: unlock,
        sendReceipt: sendReceipt,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(Routes.receipt, arguments: p.id);
    } on AppError catch (e) {
      setState(() {
        formError = e.message;
        busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locked = c.device.locked;
    final noun = c.device.type == DeviceType.tv ? l.devNounTv : l.devNounPhone;
    final installs = due.installments;
    final what = installs.isEmpty
        ? l.fullyPaid
        : installs.length == 1
            ? l.payInstallOne.replaceAll('%n%', '${installs.first.n}').replaceAll('%total%', '${c.emi.months}')
            : l.payInstallRange.replaceAll('%a%', '${installs.first.n}').replaceAll('%b%', '${installs.last.n}').replaceAll('%total%', '${c.emi.months}');
    final emiPart = installs.fold<int>(0, (s, i) => s + i.amount);
    final hint = due.fees > 0 ? l.payHintFee.replaceAll('%emi%', inr(emiPart)).replaceAll('%fee%', inr(due.fees)) : l.payHintEmi.replaceAll('%emi%', inr(emiPart));
    final willUnlock = locked && unlock;

    return AppScreen(
      title: l.payTitle,
      bottom: PrimaryButton(
        label: l.paySave.replaceAll('%amount%', inr(value)) + (willUnlock ? l.payUnlockSuffix : ''),
        busy: busy,
        onPressed: installs.isEmpty ? null : _save,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(color: c.overdue(store.now).isNotEmpty ? AppColors.badBg : AppColors.field, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                InitialsAvatar(initials: c.initials, index: c.avatar),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${c.name} · ${c.device.model}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      Text('$what${locked ? l.payNounLocked.replaceAll('%noun%', noun) : ''}', style: const TextStyle(fontSize: 13, color: AppColors.ink2)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (formError != null) ...[const SizedBox(height: 14), NoteBox(tone: Tone.bad, icon: Icons.error_outline_rounded, text: formError!)],
          const SizedBox(height: 18),
          AppField(
            label: l.walAmount,
            controller: amount,
            prefixText: '₹ ',
            keyboardType: TextInputType.number,
            inputFormatters: digitsOnly(7),
            error: amountError,
            helper: l.payHelper.replaceAll('%hint%', hint),
            onChanged: (_) => setState(() {
              amountError = null;
              formError = null;
            }),
          ),
          const SizedBox(height: 16),
          Text(l.payPaidBy, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.ink2)),
          const SizedBox(height: 6),
          Segmented<String>(
            options: const ['Cash', 'UPI', 'Card'],
            value: mode,
            onChanged: (m) => setState(() {
              mode = m;
              refError = null;
            }),
          ),
          const SizedBox(height: 16),
          AppField(
            label: mode == 'Card' ? l.payCardSlip : l.payUpiRef,
            labelSuffix: mode == 'Cash' ? l.payNotForCash : null,
            controller: reference,
            enabled: mode != 'Cash',
            mono: true,
            hint: mode == 'UPI' ? l.payUtrHint : null,
            keyboardType: TextInputType.number,
            inputFormatters: mode == 'UPI' ? digitsOnly(12) : null,
            error: refError,
          ),
          const SizedBox(height: 18),
          GroupCard(
            children: [
              if (locked)
                ListRow(
                  title: l.payUnlockNoun.replaceAll('%noun%', noun),
                  subtitle: c.overdue(store.now).length > installs.length ? l.payUnlockWhenClear : l.payUnlockAfter,
                  leading: const SoftIcon(Icons.lock_open_rounded, SoftTone.green),
                  trailing: AppToggle(value: unlock, label: l.payUnlockToggle, onChanged: (v) => setState(() => unlock = v)),
                ),
              ListRow(
                title: l.paySendReceipt,
                subtitle: c.phone,
                leading: const SoftIcon(Icons.receipt_long_outlined, SoftTone.blue),
                trailing: AppToggle(value: sendReceipt, label: l.paySendReceipt, onChanged: (v) => setState(() => sendReceipt = v)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// R-19 · Receipt
// =====================================================================

class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({super.key, required this.paymentId});

  final String paymentId;

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  bool resending = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = store.now;
    final p = store.payment(widget.paymentId);
    final c = store.customer(p.customerId);
    final next = c.nextUnpaid(now);

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            top: false,
            child: Column(
              children: [
                TopBar(title: l.rcTitle, onBack: () => Navigator.of(context).pop()),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      Center(
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF1FB077), Color(0xFF0B7A4E)]),
                            boxShadow: [BoxShadow(color: Color(0x400B7A4E), blurRadius: 22, offset: Offset(0, 10))],
                          ),
                          child: const Icon(Icons.check_rounded, color: AppColors.white, size: 40),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(inr(p.amount), textAlign: TextAlign.center, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700)),
                      if (p.unlocked)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Center(child: StatusBadge(l.rcModelUnlocked.replaceAll('%model%', c.device.model), Tone.ok)),
                        )
                      else if (c.device.locked)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Center(child: StatusBadge(l.rcStillLocked, Tone.warn)),
                        ),
                      const SizedBox(height: 20),
                      AppCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: Column(
                          children: [
                            KeyValueRow(l.rcReceipt, p.id, mono: true),
                            KeyValueRow(l.rcCustomer, c.name),
                            KeyValueRow(l.rcFor, p.forLabel),
                            KeyValueRow(l.payPaidBy, '${p.mode} · ${dayTime(p.at)}'),
                            if (p.reference != null) KeyValueRow(l.rcReference, p.reference!, mono: true),
                            KeyValueRow(l.cdNextDue, next == null ? l.fullyPaid : l.rcNextDueVal.replaceAll('%amount%', inr(next.amount)).replaceAll('%date%', dayMonth(next.due)), bold: true, last: true),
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
                          label: resending ? l.rcSending : l.rcResend,
                          height: 52,
                          onPressed: resending
                              ? null
                              : () async {
                                  setState(() => resending = true);
                                  await store.resendReceipt(p);
                                  if (!mounted) return;
                                  setState(() => resending = false);
                                  if (context.mounted) showToast(context, l.rcReceiptSent.replaceAll('%phone%', c.phone));
                                },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: PrimaryButton(label: l.actionDone, onPressed: () => Navigator.of(context).pop())),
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
