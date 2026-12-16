import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../core/launch.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../widgets/lock_mode.dart';
import '../../widgets/sheets.dart';
import '../../widgets/ui.dart';

/// R-12 · Customer — everything on one screen (client requirement): profile, EMI details,
/// lock control (Mobile lock / Apps lock), device and customer details.
class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({super.key, required this.customerId});

  final String customerId;

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  String? busy; // which action is being saved

  Future<void> _run(String key, Future<void> Function() action, String done) async {
    setState(() => busy = key);
    try {
      await action();
      if (mounted) showToast(context, done);
    } on AppError catch (e) {
      if (mounted) showToast(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => busy = null);
    }
  }

  Future<void> _changeMode(Customer c, LockMode mode) async {
    final d = c.device;
    if (mode == d.lockMode) return;
    if (mode == LockMode.apps && d.lockedApps.isEmpty) {
      final apps = await pickLockApps(context, options: d.lockableApps, current: d.lockedApps, noun: d.type.noun);
      if (apps == null || !mounted) return;
      await store.setLockedApps(c, apps);
    }
    if (!mounted) return;
    await _run('mode', () => store.setLockMode(c, mode), 'Lock type set to ${mode.label}');
  }

  Future<void> _chooseApps(Customer c) async {
    final d = c.device;
    final apps = await pickLockApps(context, options: d.lockableApps, current: d.lockedApps, noun: d.type.noun);
    if (apps == null || !mounted) return;
    await _run('apps', () => store.setLockedApps(c, apps), 'Apps updated on the ${d.type.noun}');
  }

  Future<void> _toggleLock(Customer c) async {
    final d = c.device;
    final lock = !d.locked;
    final apps = d.lockMode == LockMode.apps;
    if (lock && apps && d.lockedApps.isEmpty) {
      showToast(context, 'Choose the apps to lock first, or pick Mobile lock.', error: true);
      return;
    }
    final overdue = c.overdueAmount(store.now);
    final ok = await confirmSheet(
      context,
      title: lock ? (apps ? 'Lock apps on ${c.firstName}’s ${d.type.noun}?' : 'Lock ${c.firstName}’s ${d.type.noun}?') : 'Unlock ${c.firstName}’s ${d.type.noun}?',
      message: lock
          ? apps
              ? '${d.lockedApps.join(', ')} will show the payment screen on the ${d.model} until the payment is recorded. Calls and other apps keep working.'
              : 'The ${d.model} will show the payment screen and allow only emergency calls until the payment is recorded.'
          : overdue > 0
              ? '${inr(overdue)} is still overdue. Without a payment, it locks again after the grace period. To unlock after payment, use Record payment.'
              : 'The lock is removed and the ${d.type.noun} works normally.',
      confirmLabel: lock ? (apps ? 'Lock apps' : 'Lock ${d.type.noun}') : 'Unlock',
      danger: lock,
    );
    if (!ok) return;
    await _run('lock', () => store.setLock(c, lock), lock ? (apps ? 'Apps locked' : '${d.model} locked') : '${d.model} unlocked');
  }

  Future<void> _message(Customer c) async {
    final text = await inputSheet(
      context,
      title: 'Message on screen',
      subtitle: 'Shown on ${c.firstName}’s ${c.device.type.noun} until they tap OK.',
      label: 'Message',
      hint: 'Your EMI is due on 12 Oct. Please visit the store or pay online.',
      action: 'Send',
    );
    if (text == null) return;
    await _run('message', () => store.sendScreenMessage(c, text), 'Message sent to the ${c.device.type.noun}');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final c = store.customer(widget.customerId);
        final status = c.status(store.now);
        return AppScreen(
          title: c.name,
          subtitle: 'Customer since ${shortDate(c.since)}',
          bottom: status == CustomerStatus.closed
              ? null
              : PrimaryButton(label: 'Record payment', icon: Icons.currency_rupee_rounded, onPressed: () => Navigator.of(context).pushNamed(Routes.payment, arguments: c.id)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
            children: [
              _ProfileCard(customer: c, status: status),
              const SizedBox(height: 14),
              _EmiCard(customer: c),
              const SizedBox(height: 14),
              _ScheduleCard(customer: c),
              const SizedBox(height: 14),
              _LockCard(
                customer: c,
                busy: busy,
                onMode: (m) => _changeMode(c, m),
                onChooseApps: () => _chooseApps(c),
                onToggle: () => _toggleLock(c),
              ),
              const SizedBox(height: 14),
              _DeviceCard(customer: c, onMessage: () => _message(c)),
              const SizedBox(height: 14),
              const SectionHeader('Customer details'),
              const SizedBox(height: 8),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Column(
                  children: [
                    KeyValueRow('Mobile (WhatsApp)', c.phone),
                    KeyValueRow('Alternate number', c.altPhone ?? '—'),
                    KeyValueRow('Address', c.address.isEmpty ? '—' : c.address),
                    KeyValueRow('Customer since', shortDate(c.since), last: true),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// =====================================================================
// Profile (dark card)
// =====================================================================

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.customer, required this.status});

  final Customer customer;
  final CustomerStatus status;

  @override
  Widget build(BuildContext context) {
    final c = customer;
    Widget action(IconData icon, String label, VoidCallback? onTap) => Expanded(
          child: Material(
            color: const Color(0x14FFFFFF),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0x33FFFFFF))),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: SizedBox(
                height: 42,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 17, color: onTap == null ? const Color(0x66FFFFFF) : AppColors.gold),
                    const SizedBox(width: 6),
                    Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: onTap == null ? const Color(0x66FFFFFF) : AppColors.white)),
                  ],
                ),
              ),
            ),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: darkCardDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppGradients.gold),
                child: Text(c.initials, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navy)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.white)),
                    Text(c.phone, style: const TextStyle(fontSize: 13, color: Color(0xFFB9C6DA))),
                  ],
                ),
              ),
              StatusBadge(status.label, status.tone),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              action(Icons.call_rounded, 'Call', () => callNumber(context, c.phone)),
              const SizedBox(width: 8),
              action(Icons.chat_rounded, 'WhatsApp', () => openWhatsApp(context, c.phone)),
              const SizedBox(width: 8),
              action(Icons.notifications_active_rounded, 'Remind', status == CustomerStatus.closed ? null : () => Navigator.of(context).pushNamed(Routes.reminder, arguments: c.id)),
            ],
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// EMI details
// =====================================================================

class _EmiCard extends StatelessWidget {
  const _EmiCard({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final c = customer;
    final now = store.now;
    final e = c.emi;
    final status = c.status(now);
    final next = c.nextUnpaid(now);
    final overdueAmt = c.overdueAmount(now);
    final schedule = e.schedule(now);
    final lastDue = schedule.isEmpty ? e.firstDue : schedule.last.due;
    final paidAmount = schedule.where((i) => i.isPaid).fold<int>(0, (s, i) => s + i.amount);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SoftIcon(Icons.account_balance_wallet_rounded, SoftTone.gold, size: 36),
              const SizedBox(width: 10),
              const Expanded(child: Text('EMI details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
              StatusBadge(status.label, status.tone),
            ],
          ),
          const SizedBox(height: 12),
          if (status == CustomerStatus.overdue) ...[
            Text(inr(overdueAmt), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.bad)),
            Text('overdue · due ${dayMonth(c.overdue(now).first.due)} · ${c.daysLate(now)} days late', style: const TextStyle(fontSize: 13, color: AppColors.ink2)),
          ] else if (next != null) ...[
            Text(inr(next.amount), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            Text('next EMI on ${longDate(next.due)}', style: const TextStyle(fontSize: 13, color: AppColors.ink2)),
          ] else
            const Text('Paid in full', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.ok)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: e.months == 0 ? 0 : e.paidCount / e.months, minHeight: 8, backgroundColor: AppColors.divider, color: AppColors.ok),
          ),
          const SizedBox(height: 6),
          Text('${e.paidCount} of ${e.months} EMIs paid', style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
          const SizedBox(height: 6),
          KeyValueRow('Device price', inr(e.price)),
          KeyValueRow('Down payment', inr(e.down)),
          KeyValueRow('Loan amount', inr(e.financed)),
          KeyValueRow('EMI', '${inr(e.amount)} × ${e.months} months', bold: true),
          KeyValueRow('Paid so far', inr(paidAmount), valueColor: AppColors.ok),
          KeyValueRow('Balance', inr(e.outstanding), bold: true),
          if (next != null) KeyValueRow('Next due date', longDate(next.due)),
          KeyValueRow('Last EMI', longDate(lastDue)),
          KeyValueRow('Late fee', '${inr(Emi.lateFeePerInstallment)} per late EMI'),
          KeyValueRow('Auto-lock', e.autoLock ? 'After ${e.graceDays} days late' : 'Off', last: true),
        ],
      ),
    );
  }
}

// =====================================================================
// EMI schedule: every month
// =====================================================================

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.customer});

  final Customer customer;

  static (String, Tone) _label(InstallmentStatus s) => switch (s) {
        InstallmentStatus.paid => ('Paid', Tone.ok),
        InstallmentStatus.paidLate => ('Paid late', Tone.warn),
        InstallmentStatus.overdue => ('Overdue', Tone.bad),
        InstallmentStatus.upcoming => ('Upcoming', Tone.mute),
      };

  @override
  Widget build(BuildContext context) {
    final now = store.now;
    final e = customer.emi;
    final rows = e.schedule(now);
    final next = customer.nextUnpaid(now);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                const SoftIcon(Icons.calendar_month_rounded, SoftTone.blue, size: 36),
                const SizedBox(width: 10),
                const Expanded(child: Text('EMI schedule', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(999)),
                  child: Text('${e.paidCount}/${e.months} paid', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.gold)),
                ),
              ],
            ),
          ),
          // Column titles
          Container(
            color: AppColors.field,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: const Row(
              children: [
                SizedBox(width: 38, child: Text('No.', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.muted))),
                Expanded(child: Text('Due date', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.muted))),
                Text('Amount', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.muted)),
                SizedBox(width: 92, child: Text('Status', textAlign: TextAlign.right, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.muted))),
              ],
            ),
          ),
          for (final i in rows)
            Container(
              decoration: BoxDecoration(
                color: i.status == InstallmentStatus.overdue
                    ? const Color(0xFFFFF5F5)
                    : (next != null && i.n == next.n ? const Color(0xFFFFFAEB) : null),
                border: const Border(top: BorderSide(color: AppColors.divider)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 38,
                    child: Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i.isPaid ? AppColors.ok : (i.status == InstallmentStatus.overdue ? AppColors.bad : AppColors.muteBg),
                      ),
                      child: i.isPaid
                          ? const Icon(Icons.check_rounded, size: 15, color: AppColors.white)
                          : Text('${i.n}', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: i.status == InstallmentStatus.overdue ? AppColors.white : AppColors.ink2)),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('#${i.n} · ${shortDate(i.due)}', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                        if (i.paidOn != null)
                          Text('Paid on ${shortDate(i.paidOn!)}', style: const TextStyle(fontSize: 11.5, color: AppColors.muted))
                        else if (i.lateFee > 0)
                          Text('+ ${inr(i.lateFee)} late fee', style: const TextStyle(fontSize: 11.5, color: AppColors.bad))
                        else if (next != null && i.n == next.n)
                          const Text('Next EMI', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.goldText)),
                      ],
                    ),
                  ),
                  Text(inr(i.total), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                  SizedBox(width: 92, child: Align(alignment: Alignment.centerRight, child: StatusBadge(_label(i.status).$1, _label(i.status).$2))),
                ],
              ),
            ),
          Container(
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.divider))),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Row(
              children: [
                const Expanded(child: Text('Balance to pay', style: TextStyle(fontSize: 13.5, color: AppColors.muted))),
                Text(inr(e.outstanding), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Lock control: Mobile lock / Apps lock
// =====================================================================

class _LockCard extends StatelessWidget {
  const _LockCard({required this.customer, required this.busy, required this.onMode, required this.onChooseApps, required this.onToggle});

  final Customer customer;
  final String? busy;
  final ValueChanged<LockMode> onMode;
  final VoidCallback onChooseApps;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final c = customer;
    final d = c.device;
    final apps = d.lockMode == LockMode.apps;
    final stateText = d.released
        ? 'Released'
        : d.locked
            ? (apps ? 'Apps locked' : 'Locked')
            : 'Unlocked';
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SoftIcon(Icons.lock_rounded, SoftTone.red, size: 36),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Lock control', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    Text('Choose how this customer is locked', style: TextStyle(fontSize: 12.5, color: AppColors.muted)),
                  ],
                ),
              ),
              StatusBadge(stateText, d.released ? Tone.mute : (d.locked ? Tone.bad : Tone.ok)),
            ],
          ),
          const SizedBox(height: 12),
          if (d.released)
            const NoteBox(tone: Tone.ok, icon: Icons.verified_rounded, text: 'EMI fully paid. Locks have been removed from this device.')
          else ...[
            LockModePicker(
              mode: d.lockMode,
              apps: d.lockedApps,
              noun: d.type.noun,
              enabled: busy == null,
              onMode: onMode,
              onChooseApps: onChooseApps,
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: d.locked ? 'Unlock' : (apps ? 'Lock apps now' : 'Lock ${d.type.noun} now'),
              icon: d.locked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
              danger: !d.locked,
              busy: busy == 'lock',
              onPressed: busy != null ? null : onToggle,
            ),
            const SizedBox(height: 8),
            Text(
              c.emi.autoLock
                  ? 'If an EMI is more than ${c.emi.graceDays} days late, ${apps ? 'the chosen apps lock' : 'the ${d.type.noun} locks'} by itself.'
                  : 'Auto-lock is off for this customer. Lock manually when needed.',
              style: const TextStyle(fontSize: 12, height: 1.4, color: AppColors.muted),
            ),
            if (!d.online)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text('The device is offline. Changes are sent as soon as it reconnects.', style: TextStyle(fontSize: 12, color: AppColors.warn)),
              ),
          ],
        ],
      ),
    );
  }
}

// =====================================================================
// Device
// =====================================================================

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({required this.customer, required this.onMessage});

  final Customer customer;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    final c = customer;
    final d = c.device;
    final nav = Navigator.of(context);
    Widget action(IconData icon, String label, VoidCallback onTap) => Expanded(
          child: Material(
            color: AppColors.field,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  children: [
                    SoftIcon(icon, SoftTone.blue, size: 32),
                    const SizedBox(height: 6),
                    Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
        );

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ColorChip(PlatformStyle.icon(d.type), PlatformStyle.color(d.type), size: 38),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d.model, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    Text(PlatformStyle.name(d.type), style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                  ],
                ),
              ),
              if (!d.released) StatusBadge(d.online ? 'Online' : 'Offline', d.online ? Tone.ok : Tone.mute),
            ],
          ),
          if (d.alert != null && !d.released) ...[
            const SizedBox(height: 10),
            NoteBox(tone: Tone.warn, icon: Icons.sim_card_alert_outlined, title: d.alert, text: 'Call ${c.firstName} to confirm they still have the ${d.type.noun}.'),
          ],
          const SizedBox(height: 6),
          KeyValueRow(d.type == DeviceType.android ? 'IMEI 1' : 'Serial', d.imei1, mono: true),
          if (d.imei2 != null) KeyValueRow('IMEI 2', d.imei2!, mono: true),
          KeyValueRow('Last seen', d.lastSeen),
          if (d.type != DeviceType.tv) KeyValueRow('Location', d.location),
          if (d.type != DeviceType.tv) KeyValueRow('Camera', d.cameraBlocked ? 'Blocked' : 'Allowed'),
          KeyValueRow('Uninstall protection', d.uninstallProtection ? 'On' : 'Off', last: true),
          if (!d.released) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                if (d.type != DeviceType.tv) ...[
                  action(Icons.location_on_rounded, 'Location', () => nav.pushNamed(Routes.location, arguments: c.id)),
                  const SizedBox(width: 8),
                ],
                action(Icons.mark_chat_unread_rounded, 'Message', onMessage),
                const SizedBox(width: 8),
                action(Icons.key_rounded, 'Unlock code', () => nav.pushNamed(Routes.unlockCode, arguments: c.id)),
                const SizedBox(width: 8),
                action(Icons.tune_rounded, 'More', () => nav.pushNamed(Routes.device, arguments: c.id)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
