import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/routes.dart';
import '../../l10n/app_localizations.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../widgets/lock_mode.dart';
import '../../widgets/sheets.dart';
import '../../widgets/ui.dart';

/// R-05 · Device detail & controls
class DeviceDetailScreen extends StatefulWidget {
  const DeviceDetailScreen({super.key, required this.customerId});

  final String customerId;

  @override
  State<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<DeviceDetailScreen> {
  String? busy; // which control is being saved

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

  Future<void> _toggleLock(Customer c) async {
    final l = AppLocalizations.of(context);
    final d = c.device;
    final noun = d.type == DeviceType.tv ? l.devNounTv : l.devNounPhone;
    final lock = !d.locked;
    final overdue = c.overdueAmount(store.now);
    final ok = await confirmSheet(
      context,
      title: (lock ? l.ddLockTitle : l.ddUnlockTitle).replaceAll('%name%', c.firstName).replaceAll('%noun%', noun),
      message: lock
          ? l.ddLockMsg.replaceAll('%model%', d.model)
          : overdue > 0
              ? l.ddUnlockOverdue.replaceAll('%amount%', inr(overdue)).replaceAll('%noun%', noun)
              : l.ddUnlockNormal.replaceAll('%noun%', noun),
      confirmLabel: (lock ? l.ddLockBtn : l.ddUnlockBtn).replaceAll('%noun%', noun),
      danger: lock,
    );
    if (!ok) return;
    await _run('lock', () => store.setLock(c, lock), (lock ? l.ddModelLocked : l.ddModelUnlocked).replaceAll('%model%', d.model));
  }

  Future<void> _apps(Customer c) async {
    final l = AppLocalizations.of(context);
    final d = c.device;
    final noun = d.type == DeviceType.tv ? l.devNounTv : l.devNounPhone;
    final result = await pickLockApps(context, options: d.lockableApps, current: d.lockedApps, noun: d.type.noun);
    if (result == null) return;
    await _run('apps', () => store.setLockedApps(c, result), l.ddAppsUpdated.replaceAll('%noun%', noun));
  }

  Future<void> _message(Customer c) async {
    final l = AppLocalizations.of(context);
    final noun = c.device.type == DeviceType.tv ? l.devNounTv : l.devNounPhone;
    final text = await inputSheet(
      context,
      title: l.ddMsgTitle,
      subtitle: l.ddMsgSubtitle.replaceAll('%name%', c.firstName).replaceAll('%noun%', noun),
      label: l.ddMessage,
      hint: l.ddMsgHint,
      action: l.ddSend,
    );
    if (text == null) return;
    await _run('message', () => store.sendScreenMessage(c, text), l.ddMsgSent.replaceAll('%noun%', noun));
  }

  void _more(Customer c) {
    final l = AppLocalizations.of(context);
    showAppSheet<void>(
      context,
      title: c.device.model,
      builder: (ctx) => GroupCard(
        children: [
          ListRow(
            title: l.ddCopyId.replaceAll('%id%', c.device.idLabel),
            leading: const SoftIcon(Icons.copy_rounded, SoftTone.blue, size: 30),
            onTap: () {
              Clipboard.setData(ClipboardData(text: c.device.imei1));
              Navigator.pop(ctx);
              showToast(context, l.ddIdCopied.replaceAll('%id%', c.device.idLabel));
            },
          ),
          ListRow(
            title: l.ddOpenCustomer,
            leading: const SoftIcon(Icons.person_outline_rounded, SoftTone.purple, size: 30),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.of(context).pushNamed(Routes.customer, arguments: c.id);
            },
          ),
          ListRow(
            title: l.ddReportProblem,
            leading: const SoftIcon(Icons.support_agent_outlined, SoftTone.teal, size: 30),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.of(context).pushNamed(Routes.newRequest);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l = AppLocalizations.of(context);
        final now = store.now;
        final c = store.customer(widget.customerId);
        final d = c.device;
        final noun = d.type == DeviceType.tv ? l.devNounTv : l.devNounPhone;
        final e = c.emi;
        final overdue = c.overdueAmount(now);
        final next = c.nextUnpaid(now);
        final released = d.released;

        return AppScreen(
          title: c.name,
          trailing: IconButton(tooltip: l.ddMoreOptions, onPressed: () => _more(c), icon: const Icon(Icons.more_vert_rounded, color: AppColors.white)),
          bottom: released
              ? null
              : PrimaryButton(
                  label: (d.locked ? l.ddUnlockBtn : l.ddLockBtn).replaceAll('%noun%', noun),
                  icon: d.locked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
                  danger: !d.locked,
                  busy: busy == 'lock',
                  onPressed: () => _toggleLock(c),
                ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              // Summary
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (released) StatusBadge(l.ddReleased, Tone.mute) else StatusBadge(d.locked ? l.ddLocked : l.ddUnlocked, d.locked ? Tone.bad : Tone.info),
                        if (!released) StatusBadge(d.online ? l.ddOnline : l.ddOfflineSeen.replaceAll('%time%', d.lastSeen), d.online ? Tone.ok : Tone.mute),
                        if (d.alert != null && !released) StatusBadge(d.alert!, Tone.warn),
                      ],
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => Navigator.of(context).pushNamed(Routes.customer, arguments: c.id),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                          Text.rich(TextSpan(
                            text: '${c.phone} · ${d.idLabel} ',
                            style: const TextStyle(fontSize: 13, color: AppColors.muted),
                            children: [TextSpan(text: lastDigits(d.imei1, d.type == DeviceType.android ? 6 : 4), style: kMono.copyWith(fontSize: 13))],
                          )),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (!e.exists)
                      const SizedBox.shrink() // no EMI set up — show no EMI strip at all
                    else if (overdue > 0)
                      _DueStrip(
                        title: l.ddOverdueTitle.replaceAll('%amount%', inr(overdue)),
                        subtitle: l.ddDueSubtitle.replaceAll('%date%', dayMonth(c.overdue(now).first.due)).replaceAll('%paid%', '${e.paidCount}').replaceAll('%total%', '${e.months}'),
                        bad: true,
                        onCollect: () => Navigator.of(context).pushNamed(Routes.payment, arguments: c.id),
                      )
                    else if (next != null)
                      _DueStrip(
                        title: l.ddNextTitle.replaceAll('%amount%', inr(next.amount)).replaceAll('%date%', dayMonth(next.due)),
                        subtitle: l.ddPaidCount.replaceAll('%paid%', '${e.paidCount}').replaceAll('%total%', '${e.months}'),
                        bad: false,
                        onCollect: () => Navigator.of(context).pushNamed(Routes.payment, arguments: c.id),
                      )
                    else
                      NoteBox(tone: Tone.ok, icon: Icons.verified_rounded, text: l.ddFullyPaid),
                  ],
                ),
              ),
              if (d.alert != null && !released) ...[
                const SizedBox(height: 12),
                NoteBox(tone: Tone.warn, icon: Icons.sim_card_alert_outlined, title: d.alert, text: l.ddAlertCall.replaceAll('%name%', c.firstName).replaceAll('%noun%', noun)),
              ],
              if (!released) ...[
                const SizedBox(height: 18),
                SectionLabel(l.ddControls),
                GroupCard(
                  children: [
                    ListRow(
                      title: d.lockMode == LockMode.apps ? l.ddAppsLock : l.ddMobileLock,
                      subtitle: d.lockMode == LockMode.apps ? l.ddLocksApps.replaceAll('%apps%', d.lockedApps.isEmpty ? l.ddChosenApps : d.lockedApps.join(', ')) : l.ddLocksWhole.replaceAll('%noun%', noun),
                      leading: const SoftIcon(Icons.lock_outline_rounded, SoftTone.red),
                      trailing: AppToggle(value: d.locked, danger: true, label: l.ddScreenLock, onChanged: busy != null ? null : (_) => _toggleLock(c)),
                    ),
                    if (d.type != DeviceType.tv)
                      ListRow(
                        title: l.ddBlockCamera,
                        leading: const SoftIcon(Icons.camera_alt_outlined, SoftTone.blue),
                        trailing: AppToggle(
                          value: d.cameraBlocked,
                          label: l.ddBlockCamera,
                          onChanged: busy != null ? null : (v) => _run('camera', () => store.setCamera(c, v), v ? l.ddCameraBlocked : l.ddCameraAllowed),
                        ),
                      ),
                    ListRow(
                      title: l.ddAppLock,
                      leading: const SoftIcon(Icons.apps_rounded, SoftTone.purple),
                      trailing: Text(d.lockedApps.isEmpty ? l.ddNone : (d.lockedApps.length == 1 ? l.ddAppsCountOne : l.ddAppsCountMany).replaceAll('%n%', '${d.lockedApps.length}'), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                      showChevron: true,
                      onTap: () => _apps(c),
                    ),
                    ListRow(
                      title: l.ddUninstallProtection,
                      leading: const SoftIcon(Icons.shield_outlined, SoftTone.teal),
                      trailing: AppToggle(
                        value: d.uninstallProtection,
                        label: l.ddUninstallProtection,
                        onChanged: busy != null ? null : (v) => _run('protect', () => store.setUninstallProtection(c, v), v ? l.ddProtectOn : l.ddProtectOff),
                      ),
                    ),
                  ],
                ),
                if (!d.online)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(l.ddOfflineNote, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (d.type != DeviceType.tv) ...[
                      _Action(icon: Icons.location_on_outlined, tone: SoftTone.blue, label: l.ddLocation, onTap: () => Navigator.of(context).pushNamed(Routes.location, arguments: c.id)),
                      const SizedBox(width: 8),
                    ],
                    _Action(icon: Icons.chat_outlined, tone: SoftTone.purple, label: l.ddReminder, onTap: () => Navigator.of(context).pushNamed(Routes.reminder, arguments: c.id)),
                    const SizedBox(width: 8),
                    _Action(icon: Icons.mark_chat_unread_outlined, tone: SoftTone.teal, label: l.ddMessage, onTap: () => _message(c)),
                    const SizedBox(width: 8),
                    _Action(icon: Icons.key_outlined, tone: SoftTone.gold, label: l.ddUnlockCode, onTap: () => Navigator.of(context).pushNamed(Routes.unlockCode, arguments: c.id)),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _DueStrip extends StatelessWidget {
  const _DueStrip({required this.title, required this.subtitle, required this.bad, required this.onCollect});

  final String title;
  final String subtitle;
  final bool bad;
  final VoidCallback onCollect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: bad ? AppColors.badBg : AppColors.field, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: bad ? AppColors.bad : AppColors.ink)),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.ink2)),
              ],
            ),
          ),
          SmallButton(label: AppLocalizations.of(context).ddCollect, onPressed: onCollect),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.tone, required this.label, required this.onTap});

  final IconData icon;
  final SoftTone tone;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        radius: 14,
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 12),
        onTap: onTap,
        child: Column(
          children: [
            SoftIcon(icon, tone),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
