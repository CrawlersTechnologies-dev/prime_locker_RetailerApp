import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/routes.dart';
import '../../core/format.dart';
import '../../core/launch.dart';
import '../../data/api_client.dart';
import '../../data/app_store.dart';
import '../../data/live_mapper.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_icons.dart';
import '../../widgets/brand.dart';
import '../../widgets/sheets.dart';
import 'customers_screen.dart' show CustomerCard;

/// Customer details — client reference design: customer card (view more / less), then tabs
/// Lock Controls · EMI Details · EMI Schedule · More. Every control calls the backend, which
/// forwards it to RocketPay for RocketPay phones.
class CustomerDetailsScreen extends StatefulWidget {
  const CustomerDetailsScreen({super.key, required this.customerId});

  final String customerId;

  @override
  State<CustomerDetailsScreen> createState() => _CustomerDetailsScreenState();
}

class _CustomerDetailsScreenState extends State<CustomerDetailsScreen> {
  bool expanded = false;
  int tab = 0;
  String? busy;

  Future<void> _run(String key, Future<void> Function() action, String done) async {
    if (busy != null) return;
    setState(() => busy = key);
    try {
      await action();
      if (mounted) brandSnack(context, done);
    } catch (e) {
      if (mounted) brandSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => busy = null);
    }
  }

  Future<void> _activate(BuildContext context, Customer c) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.cdActivateQ),
        content: Text(
          (c.device.viaPartnerMdm ? l.cdActivateMsgMdm : l.cdActivateMsgLock).replaceAll('%name%', c.firstName),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.actionCancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.cdMarkActive)),
        ],
      ),
    );
    if (ok == true) await _run('activate', () => store.activateDevice(c), l.cdNowActive.replaceAll('%name%', c.firstName));
  }

  Future<void> _deleteCustomer(BuildContext context, Customer c) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.cdDeleteTitle.replaceAll('%name%', c.firstName)),
        content: Text(l.cdDeleteMsg.replaceAll('%name%', c.firstName)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.actionCancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Brand.red),
            child: Text(l.cdDeleteCustomer),
          ),
        ],
      ),
    );
    if (ok != true) return;
    // Leave the detail screen BEFORE deleting: deleteCustomer calls notifyListeners, and if this
    // screen is still mounted it would rebuild against a customer that no longer exists (crash).
    final messenger = ScaffoldMessenger.of(context);
    final doneMsg = l.cdDeleteDone.replaceAll('%name%', c.firstName);
    Navigator.of(context).pop(); // back to the customers list
    try {
      final msg = await store.deleteCustomer(c);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg ?? doneMsg), backgroundColor: Brand.card));
    } on AppError catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message), backgroundColor: Brand.red));
    }
  }

  Future<void> _uninstall(BuildContext context, Customer c) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.cdUninstallQ),
        content: Text(l.cdUninstallMsg.replaceAll('%name%', c.firstName).replaceAll('%model%', c.device.model)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.actionCancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.cdUninstall)),
        ],
      ),
    );
    if (ok == true) await _run('uninstall', () => store.uninstallDevice(c), l.cdLockUninstalled);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l = AppLocalizations.of(context);
        final c = store.tryCustomer(widget.customerId);
        if (c == null) {
          return BrandScaffold(
            title: l.cdTitle,
            body: Center(child: Text(l.cdNotInList, style: const TextStyle(color: Colors.white, fontSize: 15))),
          );
        }
        final d = c.device;
        return BrandScaffold(
          title: l.cdTitle,
          body: RefreshIndicator(
            onRefresh: store.refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
              children: [
                CustomerCard(
                  customer: c,
                  expanded: expanded,
                  onMore: () => setState(() => expanded = !expanded),
                  extra: [
                    InfoLine(icon: Icons.phone_in_talk_outlined, label: l.cdAlternative, value: c.altPhone?.replaceFirst('+91 ', '').replaceAll(' ', '') ?? '—'),
                    InfoLine(icon: Icons.phone_android_rounded, label: l.cdDevice, value: d.model),
                    InfoLine(icon: Icons.shield_outlined, label: l.cdLockedBy, value: _providerLabel(l, d)),
                    InfoLine(icon: Icons.location_on_outlined, label: l.cdAddress, value: c.address.isEmpty ? '—' : c.address),
                    InfoLine(icon: Icons.access_time_rounded, label: l.cdLastSeen, value: d.lastSeen, last: true),
                  ],
                ),
                const SizedBox(height: 10),
                // Client rule: editable only before activation (server can_edit). After activation
                // it becomes read-only and a "View more details" button is shown instead.
                if (c.canEdit && !d.released)
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Brand.gold,
                      side: const BorderSide(color: Brand.gold, width: 1.4),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => editCustomer(context, c),
                    icon: const Icon(Icons.edit_rounded),
                    label: Text(l.cdEditDetails, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                  ),
                if (d.inactive) ...[
                  const SizedBox(height: 10),
                  GoldButton(
                    label: l.cdPhoneSetupMarkActive,
                    icon: Icons.verified_outlined,
                    height: 50,
                    fontSize: 15.5,
                    busy: busy == 'activate',
                    onPressed: () => _activate(context, c),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Brand.red,
                      side: const BorderSide(color: Brand.red, width: 1.4),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: busy == 'delete' ? null : () => _deleteCustomer(context, c),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: Text(l.cdDeleteCustomer, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                  ),
                ] else if (!d.released && (!c.emi.exists || c.emi.closed)) ...[
                  Text(
                    c.emi.exists ? l.cdAllEmisPaid : l.cdNoEmiUninstall,
                    style: const TextStyle(fontSize: 13.5, color: Brand.sub),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Brand.gold,
                      side: const BorderSide(color: Brand.gold, width: 1.4),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: busy == 'uninstall' ? null : () => _uninstall(context, c),
                    icon: const Icon(Icons.lock_open_rounded),
                    label: Text(busy == 'uninstall' ? l.cdUninstalling : l.cdUninstallLock, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                  ),
                ] else if (d.released)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.lock_open_rounded, size: 16, color: Brand.sub),
                        const SizedBox(width: 6),
                        Expanded(child: Text(l.cdLockUninstalledMsg, style: const TextStyle(fontSize: 13, color: Brand.sub))),
                      ],
                    ),
                  )
                else ...[
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Brand.gold,
                      side: const BorderSide(color: Brand.gold, width: 1.4),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _viewMoreDetails(context, c),
                    icon: const Icon(Icons.badge_outlined),
                    label: Text(l.cdViewMore, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.lock_outline_rounded, size: 15, color: Brand.sub),
                        const SizedBox(width: 6),
                        Expanded(child: Text(l.cdReadOnly, style: const TextStyle(fontSize: 12.5, color: Brand.sub))),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (d.providerFailed || d.providerStatus == 'TAMPERED')
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _Banner(
                      text: d.providerStatus == 'TAMPERED'
                          ? l.cdTamper
                          : l.cdCmdFailed.replaceAll('%err%', d.providerError != null ? ': ${d.providerError}' : ''),
                      action: d.providerFailed ? l.actionRetry : null,
                      busy: busy == 'retry',
                      onAction: () => _run('retry', () => store.retryProvider(c), l.cdSentAgain),
                    ),
                  ),
                GoldCard(
                  padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Tabs(current: tab, onChanged: (i) => setState(() => tab = i)),
                      const SizedBox(height: 12),
                      (switch (tab) {
                        0 => _LockControls(customer: c, busy: busy, run: _run),
                        1 => _EmiDetails(customer: c, busy: busy, run: _run),
                        2 => _Schedule(customer: c),
                        _ => _More(customer: c, busy: busy, run: _run),
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

String _providerLabel(AppLocalizations l, Device d) {
  final who = switch (d.lockProvider) {
    'ROCKETPAY' => 'RocketPay',
    'PARTNER_MDM' => 'MDM',
    'APPLE_MDM' => 'Apple MDM',
    'NONE' => l.cdNotLocked,
    _ => l.cdPrimeLockerApp,
  };
  final s = switch (d.providerStatus) {
    'ENROLLED' => l.cdStEnrolled,
    'LOCKED' => l.cdStLocked,
    'UNLOCKED' => l.cdStUnlocked,
    'FAILED' => l.cdStFailed,
    'TAMPERED' => l.cdStTamper,
    null => '',
    final String other => other.toLowerCase(),
  };
  return s.isEmpty ? who : '$who · $s';
}

typedef _Runner = Future<void> Function(String key, Future<void> Function() action, String done);

class _Tabs extends StatelessWidget {
  const _Tabs({required this.current, required this.onChanged});

  final int current;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final tabs = [
      (Icons.lock_rounded, l.cdTabLock),
      (Icons.currency_rupee_rounded, l.cdTabEmi),
      (Icons.calendar_month_rounded, l.cdTabSchedule),
      (Icons.more_horiz_rounded, l.cdTabMore),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => onChanged(i),
                child: Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    gradient: i == current ? Brand.goldGradient : null,
                    color: i == current ? null : Brand.cardDeep,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: i == current ? Brand.gold : Brand.borderSoft, width: 1.2),
                  ),
                  child: Row(
                    children: [
                      Icon(tabs[i].$1, size: 22, color: i == current ? const Color(0xFF071735) : Colors.white),
                      const SizedBox(width: 8),
                      Text(tabs[i].$2, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: i == current ? const Color(0xFF071735) : Colors.white)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PanelTitle extends StatelessWidget {
  const _PanelTitle({required this.icon, required this.title, required this.subtitle, this.trailing});

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 2, 4, 12),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: Brand.gold, width: 1.4), color: const Color(0x14C9A24A)),
            child: Icon(icon, color: Brand.gold, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 2),
                Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, color: Brand.sub)),
                // Status pill under the title, so the title never squeezes onto several lines.
                if (trailing != null) ...[
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.centerLeft, child: trailing!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Lock Controls
// =====================================================================

class _LockControls extends StatelessWidget {
  const _LockControls({required this.customer, required this.busy, required this.run});

  final Customer customer;
  final String? busy;
  final _Runner run;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = customer;
    final d = c.device;
    final noDevice = d.id.isEmpty && AppStore.live;

    Future<void> lock(bool on) async {
      if (on) {
        // RocketPay DLC shows this title and message on the lock screen.
        final msg = await _lockMessageSheet(context, c);
        if (msg == null) return;
        await run('lock', () => store.setLock(c, true, title: l.cdDeviceLockedPill, message: msg), l.cdModelLocked.replaceAll('%model%', d.model));
        return;
      }
      final ok = await confirmSheet(
        context,
        title: (on ? l.cdLockPhoneQ : l.cdUnlockPhoneQ).replaceAll('%name%', c.firstName),
        message: on
            ? l.cdLockMsg.replaceAll('%model%', d.model) + (d.viaRocketPay ? l.cdLockMsgRp : '')
            : c.overdue(store.now).isNotEmpty
                ? l.cdUnlockMsgOverdue.replaceAll('%amount%', inr(c.overdueAmount(store.now)))
                : l.cdUnlockMsgNormal,
        confirmLabel: on ? l.cdLockDevice : l.cdUnlockDevice,
        danger: on,
      );
      if (!ok) return;
      await run(on ? 'lock' : 'unlock', () => store.setLock(c, on), (on ? l.cdModelLocked : l.cdModelUnlocked).replaceAll('%model%', d.model));
    }

    Future<void> hideApps() async {
      final picked = await _pickApps(context, title: l.cdHideAppsTitle, subtitle: l.cdHideAppsSub, options: d.lockableApps, selected: d.lockedApps);
      if (picked == null) return;
      await run('hide', () => store.setLockedApps(c, picked), picked.isEmpty ? l.cdNoAppsHidden : '${picked.length} ${l.cdAppsHiddenCount}');
    }

    Future<void> showApps() async {
      if (d.lockedApps.isEmpty) {
        brandSnack(context, l.cdNoAppsOnPhone);
        return;
      }
      final keep = await _pickApps(context, title: l.cdShowAppsTitle, subtitle: l.cdShowAppsSub, options: d.lockedApps, selected: d.lockedApps);
      if (keep == null) return;
      await run('show', () => store.setLockedApps(c, keep), l.cdAppsUpdated);
    }

    Future<void> wallpaper() async {
      try {
        final x = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80, maxWidth: 1440);
        if (x == null) return;
        await run('wall', () => store.setWallpaper(c, x.path), l.cdWallSent);
      } catch (e) {
        if (context.mounted) brandSnack(context, l.supCantOpenPhotos, error: true);
      }
    }

    Future<void> location() async {
      await run('loc', () => store.refreshLocation(c), l.cdLocUpdated);
      if (context.mounted) Navigator.of(context).pushNamed(Routes.location, arguments: c.id);
    }

    Future<void> sim() async {
      // Pull the latest SIM block from the dedicated endpoint before showing the sheet (#3).
      try {
        await store.loadSimDetails(c);
      } catch (_) {}
      if (!context.mounted) return;
      final s = d.simDetails;
      final hasSim = s != null && s.hasSim;
      showAppSheet<void>(
        context,
        title: l.cdSimDetails,
        subtitle: !hasSim
            ? l.cdSimNone
            : (s.isDualSim ? l.cdDualSim : l.cdSingleSim),
        builder: (ctx) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (s != null && s.simChanged)
              _SimAlert(
                s: s,
                onAcknowledge: () async {
                  Navigator.of(ctx).pop();
                  await store.acknowledgeSimChange(c);
                  if (context.mounted) brandSnack(context, l.cdSimCleared);
                },
              ),
            if (!hasSim) ...[
              _SheetRow(l.imei1Label, d.imei1.isEmpty ? '—' : d.imei1),
              _SheetRow(l.imei2Label, d.imei2 ?? '—'),
              _SheetRow(l.cdMobileOnRecord, c.phone),
              _SheetRow(l.cdLastSeen, d.lastSeen),
            ] else ...[
              if (s.slot1 != null && s.slot1!.present) _SimSlotCard(slot: s.slot1!),
              if (s.slot2 != null && s.slot2!.present) _SimSlotCard(slot: s.slot2!),
              if (!(s.slot1?.present ?? false) && !(s.slot2?.present ?? false)) _SheetRow(l.cdSim, l.cdNoActiveSim),
              const SizedBox(height: 6),
              _SheetRow(l.cdMobileOnRecord, c.phone),
              if (s.totalChanges > 0) _SheetRow(l.cdSimChanges, '${s.totalChanges}'),
              _SheetRow(l.cdLastSeen, d.lastSeen),
              if (s.history.isNotEmpty) ...[
                const SizedBox(height: 12),
                Align(alignment: Alignment.centerLeft, child: Text(l.cdRecentSimChanges, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Brand.sub))),
                const SizedBox(height: 6),
                for (final h in s.history.take(5)) _SimHistoryRow(h: h),
              ],
            ],
          ],
        ),
      );
    }

    void offlineLock() {
      showAppSheet<void>(
        context,
        title: l.cdOfflineLock,
        subtitle: d.viaRocketPay ? l.cdOfflineLockDlc : l.cdOfflineLockApp,
        builder: (ctx) => const SizedBox.shrink(),
      );
    }

    Future<void> reminder(bool fullScreen) async {
      final text = await inputSheet(
        context,
        title: fullScreen ? l.cdFullReminder : l.cdTextReminder,
        subtitle: (fullScreen ? l.cdFullReminderSub : l.cdTextReminderSub).replaceAll('%name%', c.firstName),
        label: l.cdMessageLabel,
        hint: l.cdReminderHint.replaceAll('%store%', store.profile.name),
        action: l.actionSend,
      );
      if (text == null || text.trim().isEmpty) return;
      await run(fullScreen ? 'full' : 'text', () => store.sendDeviceReminder(c, message: text, title: l.cdEmiReminder, fullScreen: fullScreen), l.cdReminderSent);
    }

    Future<void> siren() async {
      final ok = await confirmSheet(
        context,
        title: l.cdSirenQ.replaceAll('%name%', c.firstName),
        message: l.cdSirenMsg.replaceAll('%model%', d.model),
        confirmLabel: l.cdPlaySiren,
        danger: true,
      );
      if (!ok) return;
      await run('siren', () => store.playSiren(c), l.cdSirenSent);
    }

    Future<void> offlineCode() async {
      try {
        final code = await store.issueOfflineCode(c, untilNextDue: false);
        if (!context.mounted) return;
        showAppSheet<void>(
          context,
          title: l.cdOfflineCode,
          subtitle: l.cdOfflineCodeSub.replaceAll('%name%', c.firstName),
          builder: (ctx) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SelectableText(code, textAlign: TextAlign.center, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: 6, color: Brand.gold)),
          ),
        );
      } catch (e) {
        if (context.mounted) brandSnack(context, e.toString(), error: true);
      }
    }

    Future<void> uninstall() async {
      final ok = await confirmSheet(
        context,
        title: l.cdUninstallPhoneQ.replaceAll('%name%', c.firstName),
        message: l.cdUninstallPhoneMsg.replaceAll('%model%', d.model),
        confirmLabel: l.cdUninstallDevice,
        danger: true,
      );
      if (!ok) return;
      await run('uninstall', () async {
        await store.uninstallDevice(c, force: true);
      }, l.cdDeviceUninstalled.replaceAll('%name%', c.firstName));
    }

    final dlc = d.viaRocketPay;
    final mdm = d.viaPartnerMdm;
    // Partner MDM (6-tap QR): the controls the backend forwards to the MDM.
    final mdmTiles = <Widget>[
      ...[
        _Tile(icon: _Glyph.lock, title: l.cdTileLock, subtitle: l.cdTileLockSub, busy: busy == 'lock', onTap: noDevice || d.locked ? null : () => lock(true)),
        _Tile(icon: _Glyph.unlock, title: l.cdTileUnlock, subtitle: l.cdTileUnlockSub, busy: busy == 'unlock', onTap: noDevice || !d.locked ? null : () => lock(false)),
      ],
      _Tile(
        icon: _Glyph.whatsapp,
        title: l.cdTileSocialLock,
        subtitle: d.socialBlocked ? l.cdSocialBlocked : l.cdSocialOpen,
        toggle: d.socialBlocked,
        busy: busy == 'social',
        onToggle: noDevice ? null : (v) => run('social', () => store.setSocialMedia(c, v), v ? l.cdSocialBlockedSnack : l.cdSocialAllowedSnack),
      ),
      _Tile(
        icon: _Glyph.camera,
        title: l.cdTileCamera,
        subtitle: d.cameraBlocked ? l.cdCameraOff : l.cdCameraOn,
        toggle: d.cameraBlocked,
        busy: busy == 'camera',
        onToggle: noDevice ? null : (v) => run('camera', () => store.setCamera(c, v), v ? l.cdCameraBlockedSnack : l.cdCameraAllowedSnack),
      ),
      _Tile(
        icon: _Glyph.hide,
        title: l.cdTileHideIcon,
        subtitle: d.appHidden ? l.cdIconHidden : l.cdIconVisible,
        toggle: d.appHidden,
        busy: busy == 'hideapp',
        onToggle: noDevice ? null : (v) => run('hideapp', () => store.setAppHidden(c, v), v ? l.cdIconHiddenSnack : l.cdIconVisibleSnack),
      ),
      _Tile(icon: _Glyph.textReminder, title: l.cdTileTextReminder, subtitle: l.cdTileTextReminderSub, busy: busy == 'text', onTap: noDevice ? null : () => reminder(false)),
      _Tile(icon: _Glyph.siren, title: l.cdTileSiren, subtitle: l.cdTileSirenSub, busy: busy == 'siren', onTap: noDevice ? null : siren),
      _Tile(icon: _Glyph.location, title: l.cdTileLocation, subtitle: l.cdTileLocationSub, busy: busy == 'loc', onTap: noDevice ? null : location),
      _Tile(icon: _Glyph.offlineUnlock, title: l.cdTileOfflineUnlock, subtitle: l.cdOfflineUnlockSub1, gold: true, onTap: noDevice ? null : offlineCode),
      _Tile(icon: _Glyph.unlock, title: l.cdTileUninstall, subtitle: l.cdTileUninstallSub, busy: busy == 'uninstall', onTap: noDevice || d.released ? null : uninstall),
    ];
    final common = <Widget>[
      _Tile(icon: _Glyph.lock, title: l.cdTileLock, subtitle: l.cdTileLockSub, busy: busy == 'lock', onTap: noDevice || d.locked ? null : () => lock(true)),
      _Tile(icon: _Glyph.unlock, title: l.cdTileUnlock, subtitle: l.cdTileUnlockSub, busy: busy == 'unlock', onTap: noDevice || !d.locked ? null : () => lock(false)),
    ];
    // RocketPay DLC (Trustonic) supports only lock/unlock, reminders and unlock by code.
    final dlcTiles = <Widget>[
      ...common,
      _Tile(icon: _Glyph.textReminder, title: l.cdTileTextReminder, subtitle: l.cdTileTextReminderSub, busy: busy == 'text', onTap: noDevice ? null : () => reminder(false)),
      _Tile(icon: _Glyph.fullReminder, title: l.cdTileFullReminder, subtitle: l.cdTileFullReminderSub, busy: busy == 'full', onTap: noDevice ? null : () => reminder(true)),
      _Tile(icon: _Glyph.offlineUnlock, title: l.cdTileOfflineUnlock, subtitle: l.cdOfflineUnlockSub2, gold: true, onTap: noDevice ? null : () => _unlockByCode(context, c)),
      _Tile(icon: _Glyph.unlock, title: l.cdTileUninstall, subtitle: l.cdTileUninstallSub, busy: busy == 'uninstall', onTap: noDevice || d.released ? null : uninstall),
    ];
    final tiles = dlc ? dlcTiles : mdm ? mdmTiles : <Widget>[
      ...common,
      _Tile(
        icon: _Glyph.whatsapp,
        title: l.cdTileSocialLock,
        subtitle: l.cdSocialBlockApps,
        toggle: d.socialBlocked,
        busy: busy == 'social',
        onTap: noDevice ? null : () => run('social', () => store.setSocialMedia(c, true), l.cdSocialBlockedSnack),
        onToggle: noDevice ? null : (v) => run('social', () => store.setSocialMedia(c, v), v ? l.cdSocialBlockedSnack : l.cdSocialAllowedSnack),
      ),
      _Tile(
        icon: _Glyph.instagram,
        title: l.cdTileSocialUnlock,
        subtitle: l.cdSocialAllowApps,
        toggle: !d.socialBlocked,
        busy: busy == 'social',
        onTap: noDevice ? null : () => run('social', () => store.setSocialMedia(c, false), l.cdSocialAllowedSnack),
        onToggle: noDevice ? null : (v) => run('social', () => store.setSocialMedia(c, !v), v ? l.cdSocialAllowedSnack : l.cdSocialBlockedSnack),
      ),
      _Tile(icon: _Glyph.hide, title: l.cdTileHideApps, subtitle: d.lockedApps.isEmpty ? l.cdHideSelected : l.cdNHidden.replaceAll('%n%', '${d.lockedApps.length}'), busy: busy == 'hide', onTap: noDevice ? null : hideApps),
      _Tile(icon: _Glyph.show, title: l.cdTileShowApps, subtitle: l.cdShowAppsSub2, busy: busy == 'show', onTap: noDevice ? null : showApps),
      _Tile(icon: _Glyph.sim, title: l.cdTileSimDetails, subtitle: l.cdSimInfoSub, onTap: noDevice ? null : sim),
      _Tile(icon: _Glyph.location, title: l.cdTileLocation, subtitle: l.cdTileLocationSub, busy: busy == 'loc', onTap: noDevice ? null : location),
      _Tile(icon: _Glyph.wallRemove, title: l.cdTileWallRemove, subtitle: l.cdWallRemoveSub, busy: busy == 'wallrm', onTap: noDevice ? null : () => run('wallrm', () => store.removeWallpaper(c), l.cdWallRemoved)),
      _Tile(icon: _Glyph.wallSet, title: l.cdTileWallSet, subtitle: l.cdWallSetSub, busy: busy == 'wall', onTap: noDevice ? null : wallpaper),
      _Tile(icon: _Glyph.offlineLock, title: l.cdTileOfflineLock, subtitle: l.cdOfflineLockSub, gold: true, onTap: noDevice ? null : offlineLock),
      _Tile(icon: _Glyph.offlineUnlock, title: l.cdTileOfflineUnlock, subtitle: l.cdOfflineUnlockSub3, gold: true, onTap: noDevice ? null : () => Navigator.of(context).pushNamed(Routes.unlockCode, arguments: c.id)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PanelTitle(
          icon: Icons.shield_outlined,
          title: l.cdTabLock,
          subtitle: l.cdLockControlsSub,
          trailing: d.id.isEmpty && AppStore.live
              ? null
              : d.waitingForPhone
                  ? StatusPill(label: l.cdWaitingForPhone, color: Brand.amber)
                  : StatusPill(label: d.locked ? l.cdDeviceLockedPill : l.cdDeviceUnlockedPill, color: d.locked ? Brand.red : Brand.green, chevron: true, onTap: () => lock(!d.locked)),
        ),
        if (d.waitingForPhone)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Text(
              mdm ? l.cdWaitMdm : l.cdWaitDlc,
              style: const TextStyle(color: Brand.sub, fontSize: 13.5, height: 1.4),
            ),
          ),
        if (noDevice)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(l.cdNoPhoneEnrolled, style: const TextStyle(color: Brand.sub, fontSize: 14)),
          ),
        LayoutBuilder(builder: (context, box) {
          final cols = box.maxWidth >= 520 ? 2 : 1;
          final w = (box.maxWidth - (cols - 1) * 10) / cols;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [for (final t in tiles) SizedBox(width: w, child: t)],
          );
        }),
        if (mdm)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
            child: Text(
              l.cdMdmFooter,
              style: const TextStyle(color: Brand.sub, fontSize: 13, height: 1.4),
            ),
          ),
        if (dlc)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
            child: Text(
              l.cdDlcFooter,
              style: const TextStyle(color: Brand.sub, fontSize: 13, height: 1.4),
            ),
          ),
      ],
    );
  }
}

class _SimAlert extends StatelessWidget {
  const _SimAlert({required this.s, required this.onAcknowledge});

  final SimDetails s;
  final Future<void> Function() onAcknowledge;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final last = s.history.isNotEmpty ? s.history.first : null;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Brand.red.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Brand.red.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            const Icon(Icons.sim_card_alert_rounded, color: Brand.red, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(l.cdSimChanged, style: const TextStyle(fontWeight: FontWeight.w700, color: Brand.red))),
          ]),
          if (last != null) ...[
            const SizedBox(height: 8),
            Text('${l.cdPrevLabel}${last.previousOperator ?? '—'}${last.previousNumber != null ? ' · ${last.previousNumber}' : ''}', style: const TextStyle(fontSize: 12.5, color: Brand.sub)),
            Text('${l.cdCurrLabel}${last.newOperator ?? '—'}${last.newNumber != null ? ' · ${last.newNumber}' : ''}', style: const TextStyle(fontSize: 12.5, color: Brand.sub)),
          ],
          const SizedBox(height: 12),
          SizedBox(
            height: 42,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: Brand.red, side: BorderSide(color: Brand.red.withOpacity(0.5))),
              onPressed: onAcknowledge,
              icon: const Icon(Icons.check_rounded, size: 18),
              label: Text(l.cdAckClear),
            ),
          ),
        ],
      ),
    );
  }
}

class _SimSlotCard extends StatelessWidget {
  const _SimSlotCard({required this.slot});

  final SimSlot slot;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Brand.cardDeep,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Brand.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.sim_card_rounded, color: Brand.gold, size: 18),
            const SizedBox(width: 8),
            Text('${l.cdSimSlot}${slot.slot}', style: const TextStyle(fontWeight: FontWeight.w700, color: Brand.gold)),
            const Spacer(),
            if (slot.carrier != null && slot.carrier!.isNotEmpty)
              Flexible(child: Text(slot.carrier!, textAlign: TextAlign.right, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
          ]),
          const SizedBox(height: 8),
          if (slot.phoneNumber != null && slot.phoneNumber!.isNotEmpty) _kv(l.cdNumber, slot.phoneNumber!),
          if (slot.iccid != null && slot.iccid!.isNotEmpty) _kv('ICCID', slot.iccid!),
          if (slot.status != null && slot.status!.isNotEmpty) _kv(l.cdStatus, slot.status!),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Row(children: [
          SizedBox(width: 74, child: Text(k, style: const TextStyle(fontSize: 12.5, color: Brand.sub))),
          Expanded(child: Text(v, textDirection: isNumericText(v) ? TextDirection.ltr : null, style: const TextStyle(fontSize: 12.5))),
        ]),
      );
}

class _SimHistoryRow extends StatelessWidget {
  const _SimHistoryRow({required this.h});

  final SimChange h;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${h.previousOperator ?? '—'}  →  ${h.newOperator ?? '—'}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
          if (h.timestamp != null) Text(h.timestamp!, style: const TextStyle(fontSize: 11.5, color: Brand.sub)),
        ],
      ),
    );
  }
}

enum _Glyph { lock, unlock, whatsapp, instagram, hide, show, sim, location, wallRemove, wallSet, offlineLock, offlineUnlock, textReminder, fullReminder, camera, siren, qr }

class _GlyphBox extends StatelessWidget {
  const _GlyphBox(this.glyph);
  final _Glyph glyph;

  @override
  Widget build(BuildContext context) {
    final (Widget icon, Gradient? g, Color? fill) = switch (glyph) {
      _Glyph.lock => (const Icon(Icons.lock_rounded, color: Brand.gold, size: 30), const LinearGradient(colors: [Color(0xFF2F6BFF), Color(0xFF123A9C)]), null),
      _Glyph.unlock => (const Icon(Icons.lock_open_rounded, color: Color(0xFF071735), size: 30), Brand.goldGradient, null),
      _Glyph.whatsapp => (const FaIcon(FontAwesomeIcons.whatsapp, color: Colors.white, size: 28), const LinearGradient(colors: [Color(0xFF3DDC84), Color(0xFF128C4A)]), null),
      _Glyph.instagram => (const FaIcon(FontAwesomeIcons.instagram, color: Colors.white, size: 28),
          const LinearGradient(begin: Alignment.bottomLeft, end: Alignment.topRight, colors: [Color(0xFFFEDA75), Color(0xFFFA7E1E), Color(0xFFD62976), Color(0xFF962FBF)]), null),
      _Glyph.hide => (const Icon(Icons.visibility_off_rounded, color: Colors.white, size: 28), null, const Color(0xFF16336A)),
      _Glyph.show => (const Icon(Icons.visibility_rounded, color: Colors.white, size: 28), null, const Color(0xFF16336A)),
      _Glyph.sim => (const Icon(Icons.sim_card_rounded, color: Color(0xFF071735), size: 28), Brand.goldGradient, null),
      _Glyph.location => (const Icon(Icons.location_on_rounded, color: Brand.gold, size: 30), null, const Color(0xFF16336A)),
      _Glyph.wallRemove => (const Icon(Icons.hide_image_rounded, color: Colors.white, size: 28), null, const Color(0xFF16336A)),
      _Glyph.wallSet => (const Icon(Icons.wallpaper_rounded, color: Colors.white, size: 28), null, const Color(0xFF16336A)),
      _Glyph.offlineLock => (const Icon(Icons.wifi_off_rounded, color: Brand.gold, size: 26), null, const Color(0xFF0E3B2C)),
      _Glyph.offlineUnlock => (const Icon(Icons.wifi_rounded, color: Brand.green, size: 26), null, const Color(0xFF0E3B2C)),
      _Glyph.textReminder => (const Icon(Icons.sms_outlined, color: Colors.white, size: 28), null, const Color(0xFF16336A)),
      _Glyph.fullReminder => (const Icon(Icons.fullscreen_rounded, color: Brand.gold, size: 32), null, const Color(0xFF16336A)),
      _Glyph.camera => (const Icon(Icons.no_photography_outlined, color: Colors.white, size: 28), null, const Color(0xFF16336A)),
      _Glyph.siren => (const Icon(Icons.campaign_rounded, color: Colors.white, size: 30), const LinearGradient(colors: [Color(0xFFE5484D), Color(0xFF8E1B1F)]), null),
      _Glyph.qr => (const Icon(Icons.qr_code_2_rounded, color: Color(0xFF071735), size: 30), Brand.goldGradient, null),
    };
    final round = glyph == _Glyph.offlineLock || glyph == _Glyph.offlineUnlock;
    return Container(
      width: 54,
      height: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: g,
        color: fill,
        shape: round ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: round ? null : BorderRadius.circular(13),
        border: round ? Border.all(color: Brand.green, width: 1.4) : null,
      ),
      child: icon,
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, required this.subtitle, this.onTap, this.toggle, this.onToggle, this.busy = false, this.gold = false});

  final _Glyph icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool? toggle;
  final ValueChanged<bool>? onToggle;
  final bool busy;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null || onToggle != null;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: busy ? null : (toggle != null ? (onToggle == null ? null : () => onToggle!(!toggle!)) : onTap),
          child: Ink(
            padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0F2B5A), Color(0xFF09193A)]),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: gold ? Brand.gold : Brand.borderSoft, width: gold ? 1.5 : 1.1),
            ),
            child: Row(
              children: [
                _GlyphBox(icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600, color: Colors.white)),
                      const SizedBox(height: 3),
                      Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: Brand.sub)),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                if (busy)
                  const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.2, color: Brand.gold))
                else if (toggle != null)
                  Switch(
                    value: toggle!,
                    onChanged: onToggle,
                    activeColor: Colors.white,
                    activeTrackColor: Brand.green,
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: const Color(0xFF3A4A60),
                  )
                else
                  const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 26),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<List<String>?> _pickApps(BuildContext context, {required String title, required String subtitle, required List<String> options, required List<String> selected}) {
  final picked = {...selected};
  return showAppSheet<List<String>>(
    context,
    title: title,
    subtitle: subtitle,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final a in options)
                  CheckboxListTile(
                    value: picked.contains(a),
                    onChanged: (v) => setSheet(() => v == true ? picked.add(a) : picked.remove(a)),
                    secondary: AppBrandIcon(a),
                    title: Text(a, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                    controlAffinity: ListTileControlAffinity.trailing,
                    contentPadding: EdgeInsets.zero,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GoldButton(label: AppLocalizations.of(ctx).cdApplyToPhone, icon: Icons.check_rounded, height: 54, fontSize: 17, onPressed: () => Navigator.pop(ctx, picked.toList())),
        ],
      ),
    ),
  );
}

class _SheetRow extends StatelessWidget {
  const _SheetRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14, color: Color(0xFF5B6B82)))),
          Text(value, textDirection: isNumericText(value) ? TextDirection.ltr : null, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, this.action, this.onAction, this.busy = false});

  final String text;
  final String? action;
  final VoidCallback? onAction;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      decoration: BoxDecoration(color: const Color(0x33FF5A5F), borderRadius: BorderRadius.circular(14), border: Border.all(color: Brand.red.withAlpha(0x99))),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Brand.red),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 13.5))),
          if (action != null)
            TextButton(
              onPressed: busy ? null : onAction,
              child: busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Brand.gold)) : Text(action!, style: const TextStyle(color: Brand.gold, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }
}

// =====================================================================
// EMI Details
// =====================================================================

class _EmiDetails extends StatelessWidget {
  const _EmiDetails({required this.customer, required this.busy, required this.run});

  final Customer customer;
  final String? busy;
  final _Runner run;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = customer;
    final now = store.now;
    if (!c.hasEmi) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PanelTitle(icon: Icons.currency_rupee_rounded, title: l.cdTabEmi, subtitle: l.cdNoEmiYet),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
            child: Text(l.cdEmiIntro, style: const TextStyle(fontSize: 14, color: Brand.sub, height: 1.4)),
          ),
          GoldButton(label: l.cdSetupEmi, icon: Icons.add_rounded, height: 54, fontSize: 17, busy: busy == 'emi', onPressed: () => _setupEmi(context, c, run)),
        ],
      );
    }
    final e = c.emi;
    final next = c.nextUnpaid(now);
    final overdue = c.overdue(now);
    final rows = <(String, String, bool)>[
      (l.cdProductPrice, inr(e.price), false),
      (l.cdDownPayment, inr(e.down), false),
      (l.cdFinanced, inr(e.financed), false),
      (l.cdMonthlyEmi, '${inr(e.amount)} × ${e.months}', false),
      (l.cdPaid, '${e.paidCount} ${l.cdOf} ${e.months}', false),
      (l.cdOutstanding, inr(e.outstanding), false),
      (l.cdNextDue, next == null ? l.cdFullyPaid : '${shortDate(next.due)} · ${inr(next.total)}', false),
      if (overdue.isNotEmpty) (l.cdOverdue, '${inr(c.overdueAmount(now))} · ${c.daysLate(now)} ${l.cdDaysLate}', true),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PanelTitle(
          icon: Icons.currency_rupee_rounded,
          title: l.cdTabEmi,
          subtitle: e.closed ? l.cdPaidInFull : overdue.isNotEmpty ? l.cdPaymentOverdue : l.cdOnTrack,
          trailing: StatusPill(label: e.closed ? l.cdClosed : overdue.isNotEmpty ? l.cdOverdue : l.statusActive, color: e.closed ? const Color(0xFF9AA6BA) : overdue.isNotEmpty ? Brand.amber : Brand.green),
        ),
        for (final (k, v, isOverdue) in rows)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 11),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Brand.line))),
            child: Row(
              children: [
                Expanded(child: Text(k, style: const TextStyle(fontSize: 14.5, color: Brand.sub))),
                Text(v, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: isOverdue ? Brand.amber : Colors.white)),
              ],
            ),
          ),
        if (!e.closed && e.contractId != null) _AutoPay(customer: c, busy: busy, run: run),
        const SizedBox(height: 14),
        if (!e.closed)
          Row(
            children: [
              Expanded(child: GoldButton(label: l.cdRecordPayment, icon: Icons.payments_outlined, height: 52, fontSize: 15.5, onPressed: () => Navigator.of(context).pushNamed(Routes.payment, arguments: c.id))),
              const SizedBox(width: 10),
              Expanded(child: GoldButton(label: l.cdSendReminder, icon: Icons.notifications_active_outlined, height: 52, fontSize: 15.5, onPressed: () => Navigator.of(context).pushNamed(Routes.reminder, arguments: c.id))),
            ],
          ),
        if (e.contractId != null) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: busy == 'agreement'
                  ? null
                  : () => run('agreement', () async {
                        final url = await store.fetchAgreementUrl(c);
                        if (context.mounted) await openLink(context, url);
                      }, l.cdAgreementOpened),
              icon: const Icon(Icons.description_outlined),
              label: Text(l.cdViewAgreement),
            ),
          ),
        ],
      ],
    );
  }
}

/// Cashfree UPI AutoPay: the customer approves once and each EMI is collected automatically.
class _AutoPay extends StatelessWidget {
  const _AutoPay({required this.customer, required this.busy, required this.run});

  final Customer customer;
  final String? busy;
  final _Runner run;

  // White label + icon with a soft gold border, so the buttons read on the dark AutoPay card.
  static final ButtonStyle _autopayBtn = OutlinedButton.styleFrom(
    foregroundColor: Colors.white,
    side: const BorderSide(color: Brand.borderSoft),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final e = customer.emi;
    final st = (e.mandateStatus ?? 'NOT_CREATED').toUpperCase();
    final (label, color) = switch (st) {
      'ACTIVE' => (l.cdOn, Brand.green),
      'PENDING_AUTH' => (l.cdWaitingCustomer, Brand.amber),
      'FAILED' => (l.cdFailed, const Color(0xFFD93A3F)),
      'CANCELLED' => (l.cdCancelled, const Color(0xFF9AA6BA)),
      _ => (l.cdOff, const Color(0xFF9AA6BA)),
    };
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(color: const Color(0x10FFFFFF), borderRadius: BorderRadius.circular(14), border: Border.all(color: Brand.borderSoft)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.autorenew_rounded, color: Brand.gold, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(l.cdUpiAutopay, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white))),
              StatusPill(label: label, color: color),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            st == 'ACTIVE'
                ? l.cdAutopayActive.replaceAll('%amount%', inr(e.amount)) + (e.mandateUmrn != null ? '${l.cdUmrnPrefix}${e.mandateUmrn}' : '')
                : st == 'PENDING_AUTH'
                    ? l.cdAutopayPending
                    : l.cdAutopayOff,
            style: const TextStyle(fontSize: 13.5, height: 1.4, color: Brand.sub),
          ),
          const SizedBox(height: 10),
          if (st == 'PENDING_AUTH' && e.mandateUrl != null)
            Row(
              children: [
                Expanded(child: OutlinedButton.icon(style: _autopayBtn, onPressed: () => _showLink(context, e.mandateUrl!), icon: const Icon(Icons.qr_code_rounded), label: Text(l.cdShowQrLink))),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: _autopayBtn,
                    onPressed: busy == 'mandate' ? null : () => run('mandate', () async {
                      final s = await store.checkMandate(customer);
                      if (s != 'ACTIVE') throw AppError(l.cdNotApproved);
                    }, l.cdAutopayOn),
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(l.cdCheckStatus),
                  ),
                ),
              ],
            )
          else if (st != 'ACTIVE')
            OutlinedButton.icon(
              style: _autopayBtn,
              onPressed: busy == 'mandate'
                  ? null
                  : () => run('mandate', () async {
                        final url = await store.createMandate(customer);
                        if (context.mounted) await _showLink(context, url);
                      }, l.cdAutopayReady),
              icon: const Icon(Icons.add_link_rounded),
              label: Text(l.cdSetupAutopay),
            ),
        ],
      ),
    );
  }

  Future<void> _showLink(BuildContext context, String url) {
    final l = AppLocalizations.of(context);
    return showAppSheet<void>(
      context,
      title: l.cdApproveAutopay,
      subtitle: l.cdApproveAutopaySub,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: QrImageView(data: url, size: 220, backgroundColor: Colors.white)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: url));
              brandSnack(ctx, l.cdLinkCopied);
            },
            icon: const Icon(Icons.copy_rounded),
            label: Text(l.cdCopyLink),
          ),
          const SizedBox(height: 8),
          GoldButton(label: l.actionDone, onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    );
  }
}

Future<void> _setupEmi(BuildContext context, Customer c, _Runner run) async {
  final l = AppLocalizations.of(context);
  final price = TextEditingController();
  final down = TextEditingController(text: '0');
  var months = 6;
  final now = store.now;
  var first = DateTime(now.year, now.month + 1, now.day > 28 ? 28 : now.day);
  String? error;
  final ok = await showAppSheet<bool>(
    context,
    title: l.cdSetupEmi,
    subtitle: '${l.cdSetupEmiForPrefix}${c.name} · ${c.device.model}',
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) {
        final p = parseAmount(price.text) ?? 0;
        final dn = parseAmount(down.text) ?? 0;
        final monthly = months > 0 && p > dn ? ((p - dn) / months).ceil() : 0;
        InputDecoration deco(String label) => InputDecoration(labelText: label, prefixText: '₹ ', border: const OutlineInputBorder(), isDense: true);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(controller: price, keyboardType: TextInputType.number, decoration: deco(l.cdProductPrice), onChanged: (_) => set(() => error = null)),
            const SizedBox(height: 12),
            TextField(controller: down, keyboardType: TextInputType.number, decoration: deco(l.cdDownPayment), onChanged: (_) => set(() => error = null)),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: months,
              decoration: InputDecoration(labelText: l.cdMonths, border: const OutlineInputBorder(), isDense: true),
              items: [for (final m in const [3, 4, 6, 8, 9, 10, 12, 15, 18, 24]) DropdownMenuItem(value: m, child: Text('$m ${l.cdMonthsWord}'))],
              onChanged: (v) => set(() => months = v ?? months),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.event_rounded),
              label: Text('${l.cdFirstEmiOnPrefix}${shortDate(first)}'),
              onPressed: () async {
                final picked = await showDatePicker(context: ctx, initialDate: first, firstDate: now, lastDate: DateTime(now.year + 1, now.month, now.day));
                if (picked != null) set(() => first = picked);
              },
            ),
            const SizedBox(height: 10),
            Text(monthly > 0 ? '${l.cdMonthlyAboutPrefix}${inr(monthly)} × $months' : l.cdEnterPriceDown, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            if (error != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(error!, style: const TextStyle(color: Color(0xFFD93A3F)))),
            const SizedBox(height: 14),
            GoldButton(
              label: l.cdSaveEmi,
              icon: Icons.check_rounded,
              height: 54,
              fontSize: 17,
              onPressed: () {
                if (p <= 0) return set(() => error = l.cdEnterProductPrice);
                if (dn >= p) return set(() => error = l.cdDownLessThanPrice);
                Navigator.pop(ctx, true);
              },
            ),
          ],
        );
      },
    ),
  );
  if (ok != true) return;
  await run('emi', () => store.attachEmi(c, price: parseAmount(price.text) ?? 0, down: parseAmount(down.text) ?? 0, months: months, firstDue: first), l.cdEmiSetup);
}

// =====================================================================
// EMI Schedule
// =====================================================================

class _Schedule extends StatelessWidget {
  const _Schedule({required this.customer});
  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = customer;
    if (!c.hasEmi) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Text(l.cdNoEmiSchedule, style: const TextStyle(color: Brand.sub, fontSize: 14.5)),
      );
    }
    final rows = c.emi.schedule(store.now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PanelTitle(icon: Icons.calendar_month_rounded, title: l.cdTabSchedule, subtitle: '${c.emi.paidCount} ${l.cdOf} ${c.emi.months} ${l.cdPaidWord}'),
        for (final i in rows)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(color: Brand.cardDeep, borderRadius: BorderRadius.circular(12), border: Border.all(color: Brand.line)),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Brand.borderSoft)),
                  child: Text('${i.n}', style: const TextStyle(color: Brand.gold, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(shortDate(i.due), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                      Text(
                        i.isPaid ? '${l.cdPaidPrefix}${i.paidOn != null ? shortDate(i.paidOn!) : ''}' : i.lateFee > 0 ? '${l.cdInclPrefix}${inr(i.lateFee)}${l.cdLateFeeSuffix}' : l.cdDue,
                        style: const TextStyle(fontSize: 12.5, color: Brand.sub),
                      ),
                    ],
                  ),
                ),
                Text(inr(i.isPaid ? (i.paidAmount ?? i.amount) : i.total), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                const SizedBox(width: 10),
                StatusPill(
                  label: switch (i.status) {
                    InstallmentStatus.paid => l.cdStatusPaid,
                    InstallmentStatus.paidLate => l.cdPaidLate,
                    InstallmentStatus.overdue => l.cdOverdue,
                    InstallmentStatus.upcoming => l.cdUpcoming,
                  },
                  color: switch (i.status) {
                    InstallmentStatus.paid => Brand.green,
                    InstallmentStatus.paidLate => Brand.amber,
                    InstallmentStatus.overdue => Brand.red,
                    InstallmentStatus.upcoming => const Color(0xFF9AA6BA),
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// =====================================================================
// More
// =====================================================================

class _More extends StatelessWidget {
  const _More({required this.customer, required this.busy, required this.run});

  final Customer customer;
  final String? busy;
  final _Runner run;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = customer;
    final d = c.device;
    Future<void> message() async {
      final text = await inputSheet(context, title: l.cdMessageOnScreen, subtitle: l.cdMessageOnScreenSub.replaceAll('%name%', c.firstName), label: l.cdMessageLabel, hint: l.cdMessageHint, action: l.actionSend);
      if (text == null || text.trim().isEmpty) return;
      await run('msg', () => store.sendScreenMessage(c, text.trim()), l.cdMessageSent);
    }

    final items = <(IconData, String, String, VoidCallback?)>[
      (Icons.call_rounded, l.cdCallCustomer, c.phone, () => callNumber(context, c.phone)),
      (FontAwesomeIcons.whatsapp, l.actionWhatsApp, c.phone, () => openWhatsApp(context, c.phone)),
      (Icons.chat_bubble_outline_rounded, l.cdMessageOnScreen, d.lockMessage ?? l.cdShowMessage, d.id.isEmpty && AppStore.live ? null : message),
      (Icons.volume_up_rounded, l.cdAudioReminder, l.cdAudioReminderSub, () => Navigator.of(context).pushNamed(Routes.reminder, arguments: c.id)),
      (Icons.receipt_long_rounded, l.cdPaymentsReceipts, '${store.paymentsOf(c.id).length} ${l.cdRecorded}', () => Navigator.of(context).pushNamed(Routes.schedule, arguments: c.id)),
      (Icons.draw_outlined, l.cdSignature, c.signatureUrl == null ? l.cdNotUploaded : l.cdViewSignature, c.signatureUrl == null ? null : () => _image(context, l.cdSignature, c.signatureUrl!)),
      (Icons.phone_android_rounded, l.cdLockType, '${d.model} · ${_providerLabel(l, d)}', null),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PanelTitle(icon: Icons.more_horiz_rounded, title: l.cdTabMore, subtitle: l.cdMoreSub),
        for (final (icon, title, sub, onTap) in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Opacity(
              opacity: onTap == null ? 0.5 : 1,
              child: ListTile(
                onTap: onTap,
                tileColor: Brand.cardDeep,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: Brand.line)),
                leading: GoldOutlineIcon(icon, size: 40),
                title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15.5)),
                subtitle: Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Brand.sub, fontSize: 13)),
                trailing: busy == 'msg' && title == l.cdMessageOnScreen
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Brand.gold))
                    : const Icon(Icons.chevron_right_rounded, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }
}

void _image(BuildContext context, String title, String url) {
  final src = api.mediaUrl(url);
  showAppSheet<void>(
    context,
    title: title,
    builder: (ctx) => ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: src == null
          ? const SizedBox.shrink()
          // Keep the photo / signature inside the sheet — a tall image used to overflow the box.
          : ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.6),
              child: Image.network(src, headers: api.authHeader, fit: BoxFit.contain, errorBuilder: (_, __, ___) => Text(AppLocalizations.of(ctx).cdImgLoadFail2)),
            ),
    ),
  );
}

/// Lock-screen message for RocketPay DLC (shown with the title "Device locked").
Future<String?> _lockMessageSheet(BuildContext context, Customer c) {
  final l = AppLocalizations.of(context);
  final amount = c.overdue(store.now).isNotEmpty ? c.overdueAmount(store.now) : (c.nextUnpaid(store.now)?.total ?? 0);
  final controller = TextEditingController(
    text: amount > 0
        ? l.cdLockMsgDefault.replaceAll('%amount%', inr(amount)).replaceAll('%store%', store.profile.name)
        : l.cdLockMsgContact.replaceAll('%store%', store.profile.name),
  );
  return showAppSheet<String>(
    context,
    title: l.cdLockPhoneQ.replaceAll('%name%', c.firstName),
    subtitle: l.cdLockMsgSheetSub.replaceAll('%model%', c.device.model),
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          maxLines: 3,
          maxLength: 200,
          decoration: InputDecoration(labelText: l.cdLockScreenMsgLabel, border: const OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        GoldButton(
          label: l.cdLockDevice,
          icon: Icons.lock_rounded,
          height: 54,
          fontSize: 17,
          onPressed: () => Navigator.pop(ctx, controller.text.trim().isEmpty ? l.cdPleaseContact.replaceAll('%store%', store.profile.name) : controller.text.trim()),
        ),
      ],
    ),
  );
}

/// RocketPay DLC unlock by code: the locked phone shows a challenge, RocketPay returns the answer.
Future<void> _unlockByCode(BuildContext context, Customer c) {
  final l = AppLocalizations.of(context);
  final challenge = TextEditingController();
  String? code;
  String? error;
  var busy = false;
  return showAppSheet<void>(
    context,
    title: l.cdOfflineUnlockTitle,
    subtitle: l.cdOfflineUnlockSheetSub.replaceAll('%name%', c.firstName),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: challenge,
            keyboardType: TextInputType.number,
            enabled: code == null,
            decoration: InputDecoration(labelText: l.cdCodeOnPhone, border: const OutlineInputBorder(), errorText: error),
            onChanged: (_) => set(() => error = null),
          ),
          const SizedBox(height: 12),
          if (code == null)
            GoldButton(
              label: l.cdGetUnlockCode,
              icon: Icons.key_rounded,
              height: 54,
              fontSize: 17,
              busy: busy,
              onPressed: () async {
                set(() => busy = true);
                try {
                  final v = await store.unlockCodeForChallenge(c, challenge.text);
                  set(() { code = v; busy = false; });
                } catch (e) {
                  set(() { error = e.toString(); busy = false; });
                }
              },
            )
          else ...[
            Text(l.cdUnlockCodeLabel, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Color(0xFF5B6B82))),
            const SizedBox(height: 6),
            SelectableText(code!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: 4)),
            const SizedBox(height: 6),
            Text(l.cdUnlockCodeHint, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Color(0xFF5B6B82))),
          ],
        ],
      ),
    ),
  );
}

/// Edit sheet (only while Inactive): name, mobile, alternative number, loan by.
/// Read-only full customer info, shown after the phone is activated (details can't be edited).
Future<void> _viewMoreDetails(BuildContext context, Customer c) {
  final l = AppLocalizations.of(context);
  final mobile = digitsOf(c.phone).length > 10 ? digitsOf(c.phone).substring(digitsOf(c.phone).length - 10) : digitsOf(c.phone);
  return showAppSheet<void>(
    context,
    title: c.name,
    subtitle: l.cdDetailsReadOnly,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (c.photoUrl != null && c.photoUrl!.isNotEmpty)
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(c.photoUrl!, width: 120, height: 150, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox()),
            ),
          ),
        const SizedBox(height: 10),
        InfoLine(icon: Icons.badge_outlined, label: l.cdCustomerId, value: c.customerCode.isEmpty ? '—' : c.customerCode),
        InfoLine(icon: Icons.call_rounded, label: l.cdMobile, value: mobile),
        InfoLine(icon: Icons.call_outlined, label: l.cdAlternate, value: (c.altPhone ?? '').isEmpty ? '—' : c.altPhone!),
        InfoLine(icon: Icons.smartphone_rounded, label: l.cdModel, value: c.device.model),
        InfoLine(icon: Icons.tag_rounded, label: l.imei1Label, value: c.device.imei1.isEmpty ? '—' : c.device.imei1, mono: true),
        InfoLine(icon: Icons.tag_rounded, label: l.imei2Label, value: (c.device.imei2 ?? '').isEmpty ? '—' : c.device.imei2!, mono: true),
        InfoLine(icon: Icons.account_balance_rounded, label: l.cdLoanBy, value: c.loanBy.isEmpty ? '—' : c.loanBy),
        InfoLine(icon: Icons.location_on_outlined, label: l.cdAddress, value: c.address.isEmpty ? '—' : c.address, last: true),
      ],
    ),
  );
}

Future<void> editCustomer(BuildContext context, Customer c) async {
  final l = AppLocalizations.of(context);
  final name = TextEditingController(text: c.name);
  final mobile = TextEditingController(text: digitsOf(c.phone).length > 10 ? digitsOf(c.phone).substring(digitsOf(c.phone).length - 10) : digitsOf(c.phone));
  final alt = TextEditingController(text: digitsOf(c.altPhone ?? ''));
  final imei1 = TextEditingController(text: c.device.imei1);
  final imei2 = TextEditingController(text: c.device.imei2 ?? '');
  String? loan = LiveMapper.loanProviders.entries.where((e) => e.value == c.loanBy).map((e) => e.key).firstOrNull;
  var busy = false;
  String? error;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) {
        InputDecoration deco(String label) => InputDecoration(
              labelText: label,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            );
        Future<void> save() async {
          setSheet(() {
            busy = true;
            error = null;
          });
          try {
            await store.updateCustomer(c, name: name.text, mobile: mobile.text, altMobile: alt.text, loanProvider: loan, imei1: imei1.text, imei2: imei2.text);
            if (ctx.mounted) Navigator.of(ctx).pop();
            if (context.mounted) brandSnack(context, l.cdDetailsSaved);
          } on AppError catch (e) {
            setSheet(() => error = e.message);
          } finally {
            if (ctx.mounted) setSheet(() => busy = false);
          }
        }

        return Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + MediaQuery.of(ctx).viewInsets.bottom),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.cdEditDetails, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Color(0xFF07182E))),
                const SizedBox(height: 4),
                Text(l.cdEditUntilActive, style: const TextStyle(fontSize: 13.5, color: Color(0xFF5B6B82))),
                const SizedBox(height: 16),
                TextField(controller: name, textCapitalization: TextCapitalization.words, decoration: deco(l.cdCustomerName)),
                const SizedBox(height: 12),
                TextField(controller: mobile, keyboardType: TextInputType.phone, maxLength: 10, decoration: deco(l.cdMobileNumber).copyWith(counterText: '')),
                const SizedBox(height: 12),
                TextField(controller: alt, keyboardType: TextInputType.phone, maxLength: 10, decoration: deco(l.cdAlternativeNumber).copyWith(counterText: '')),
                const SizedBox(height: 12),
                TextField(controller: imei1, keyboardType: TextInputType.number, maxLength: 15, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: deco(l.imei1Label).copyWith(counterText: '')),
                const SizedBox(height: 12),
                TextField(controller: imei2, keyboardType: TextInputType.number, maxLength: 15, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: deco(l.imei2Label).copyWith(counterText: '')),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: loan,
                  isExpanded: true,
                  decoration: deco(l.cdLoanByField),
                  items: [
                    for (final e in LiveMapper.loanProviders.entries) DropdownMenuItem(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis)),
                  ],
                  onChanged: (v) => setSheet(() => loan = v),
                ),
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Text(error!, style: const TextStyle(fontSize: 13.5, color: Brand.red)),
                ],
                const SizedBox(height: 16),
                GoldButton(label: l.cdSaveChanges, icon: Icons.check_rounded, busy: busy, onPressed: busy ? null : save),
                // Inactive customers only reach this sheet (not the detail screen), so the delete
                // option lives here too. Deleting refunds the key to the parent (backend).
                if (c.device.inactive) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Brand.red,
                      side: const BorderSide(color: Brand.red, width: 1.3),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: Text(l.cdDeleteCustomer, style: const TextStyle(fontWeight: FontWeight.w700)),
                    onPressed: busy
                        ? null
                        : () async {
                            final ok = await showDialog<bool>(
                              context: ctx,
                              builder: (dctx) => AlertDialog(
                                title: Text(l.cdDeleteTitle.replaceAll('%name%', c.firstName)),
                                content: Text(l.cdDeleteMsg.replaceAll('%name%', c.firstName)),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(dctx, false), child: Text(l.actionCancel)),
                                  TextButton(
                                    onPressed: () => Navigator.pop(dctx, true),
                                    style: TextButton.styleFrom(foregroundColor: Brand.red),
                                    child: Text(l.cdDeleteCustomer),
                                  ),
                                ],
                              ),
                            );
                            if (ok != true) return;
                            // Close the sheet BEFORE deleting. deleteCustomer calls notifyListeners;
                            // if the sheet is still open it rebuilds against the removed customer and
                            // throws the framework '_dependents.isEmpty' assertion.
                            final messenger = ScaffoldMessenger.of(context);
                            final doneMsg = l.cdDeleteDone.replaceAll('%name%', c.firstName);
                            if (ctx.mounted) Navigator.of(ctx).pop();
                            try {
                              final msg = await store.deleteCustomer(c);
                              messenger
                                ..hideCurrentSnackBar()
                                ..showSnackBar(SnackBar(content: Text(msg ?? doneMsg), backgroundColor: Brand.card));
                            } on AppError catch (e) {
                              messenger
                                ..hideCurrentSnackBar()
                                ..showSnackBar(SnackBar(content: Text(e.message), backgroundColor: Brand.red));
                            }
                          },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    ),
  );
  name.dispose();
  mobile.dispose();
  alt.dispose();
}
