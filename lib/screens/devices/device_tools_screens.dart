import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../core/format.dart';
import '../../core/launch.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../widgets/ui.dart';

// =====================================================================
// R-14 · Live location
// =====================================================================

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key, required this.customerId});

  final String customerId;

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  bool refreshing = false;

  Future<void> _refresh(Customer c) async {
    setState(() => refreshing = true);
    await store.refreshLocation(c);
    if (!mounted) return;
    setState(() => refreshing = false);
    showToast(context, AppLocalizations.of(context).dtLocUpdated);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l = AppLocalizations.of(context);
        final c = store.customer(widget.customerId);
        final d = c.device;
        return AppScreen(
          title: l.dtLocTitle,
          trailing: IconButton(
            tooltip: l.dtRefresh,
            onPressed: refreshing ? null : () => _refresh(c),
            icon: refreshing
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white))
                : const Icon(Icons.refresh_rounded, color: AppColors.white),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Align(alignment: Alignment.centerLeft, child: Text('${c.name} · ${d.model}', style: const TextStyle(fontSize: 14, color: AppColors.muted))),
              ),
              // TODO(map): replace with google_maps_flutter once the API sends lat/lng.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: const CustomPaint(painter: _MapPainter(), child: SizedBox.expand()),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + MediaQuery.of(context).padding.bottom),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const SoftIcon(Icons.location_on_rounded, SoftTone.blue, size: 42),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(d.location, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                Text(l.dtLocAccuracy.replaceAll('%time%', d.lastSeen.toLowerCase()), style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: SecondaryButton(
                              label: l.dtHistory,
                              icon: Icons.history_rounded,
                              // TODO(api): GET /retailer/devices/:id/locations — history list like the admin panel (A-15).
                              onPressed: () => showToast(context, l.dtLocHistoryToast),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: PrimaryButton(label: l.dtDirections, icon: Icons.directions_outlined, height: 48, onPressed: () => openDirections(context, d.location))),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Simple street-grid map with a pin, until a real map is wired in.
class _MapPainter extends CustomPainter {
  const _MapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFEEF0EA));
    final grid = Paint()
      ..color = const Color(0xFFE2E5DC)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 44) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 44) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final road = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, size.height * 0.55, size.width, 12), road);
    canvas.drawRect(Rect.fromLTWH(size.width * 0.36, 0, 12, size.height), road);
    canvas.drawRect(Rect.fromLTWH(0, size.height * 0.8, size.width, 8), road);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.62, size.height * 0.1, size.width * 0.22, size.height * 0.16), const Radius.circular(12)),
      Paint()..color = const Color(0xFFDDE8D6),
    );
    final c = Offset(size.width * 0.5, size.height * 0.46);
    canvas.drawCircle(c, 28, Paint()..color = const Color(0x2E1F3D7A));
    canvas.drawCircle(c, 11, Paint()..color = Colors.white);
    canvas.drawCircle(c, 8, Paint()..color = AppColors.navy);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =====================================================================
// R-15 · Offline unlock code
// =====================================================================

class UnlockCodeScreen extends StatefulWidget {
  const UnlockCodeScreen({super.key, required this.customerId});

  final String customerId;

  @override
  State<UnlockCodeScreen> createState() => _UnlockCodeScreenState();
}

class _UnlockCodeScreenState extends State<UnlockCodeScreen> {
  bool untilNextDue = true;
  String? code;
  bool busy = false;

  Future<void> _create(Customer c) async {
    setState(() => busy = true);
    try {
      final v = await store.issueOfflineCode(c, untilNextDue: untilNextDue);
      if (mounted) setState(() => code = v);
    } on AppError catch (e) {
      if (mounted) showToast(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = store.now;
    final c = store.customer(widget.customerId);
    final next = c.nextUnpaid(now);
    final nextDue = next == null ? null : (next.due.isBefore(now) ? c.emi.dueDate(next.n + 1) : next.due);
    final pretty = code == null ? '' : '${code!.substring(0, 3)} ${code!.substring(3)}';
    final message = code == null
        ? ''
        : 'Your Prime Locker unlock code is $code. Type it on the lock screen of your ${c.device.model}. It works once.';

    return AppScreen(
      title: l.dtUnlockTitle,
      bottom: code == null
          ? PrimaryButton(label: l.dtCreateCode, busy: busy, onPressed: () => _create(c))
          : Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: l.dtCopy,
                    icon: Icons.copy_rounded,
                    height: 52,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: code!));
                      showToast(context, l.dtCodeCopied);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: PrimaryButton(label: l.dtSendWhatsApp, icon: Icons.send_rounded, onPressed: () => openWhatsApp(context, c.phone, text: message))),
              ],
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            l.dtUnlockIntro.replaceAll('%name%', c.firstName).replaceAll('%model%', c.device.model),
            style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.ink2),
          ),
          const SizedBox(height: 18),
          Text(l.dtUnlockFor, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.ink2)),
          const SizedBox(height: 8),
          OptionCard(
            title: l.dtUntilNextDue,
            subtitle: nextDue == null ? l.dtStaysUnlocked : l.dtLocksAgain.replaceAll('%date%', dayMonth(nextDue)),
            selected: untilNextDue,
            onTap: code != null ? null : () => setState(() => untilNextDue = true),
          ),
          const SizedBox(height: 8),
          OptionCard(
            title: l.dtTwentyFourH,
            subtitle: l.dtTimeToArrange,
            selected: !untilNextDue,
            onTap: code != null ? null : () => setState(() => untilNextDue = false),
          ),
          if (code != null) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: AppColors.field,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0x99D4A537), width: 1.5),
              ),
              child: Column(
                children: [
                  Text(l.dtOneTimeCode, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.5, color: AppColors.goldText)),
                  const SizedBox(height: 6),
                  SelectableText(pretty, style: kMono.copyWith(fontSize: 38, fontWeight: FontWeight.w700, letterSpacing: 4, color: AppColors.ink)),
                  const SizedBox(height: 4),
                  Text(l.dtWorksOnce.replaceAll('%when%', untilNextDue ? l.dtExpiresNextDue : l.dtExpires24h), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: () => setState(() => code = null),
                child: Text(l.dtCreateDifferent, style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w500)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// =====================================================================
// R-20 · Send reminder
// =====================================================================

class SendReminderScreen extends StatefulWidget {
  const SendReminderScreen({super.key, required this.customerId});

  final String customerId;

  @override
  State<SendReminderScreen> createState() => _SendReminderScreenState();
}

class _SendReminderScreenState extends State<SendReminderScreen> {
  late final Customer c = store.customer(widget.customerId);
  late String template = c.status(store.now) == CustomerStatus.overdue ? 'overdue' : 'reminder';
  String language = 'English';
  bool audio = false;
  bool busy = false;

  String _preview() {
    final now = store.now;
    final overdue = c.overdue(now);
    final inst = overdue.isNotEmpty ? overdue.first : c.nextUnpaid(now);
    final amount = inr(inst?.amount ?? c.emi.amount);
    final due = inst == null ? '' : dayMonth(inst.due);
    if (template == 'overdue') {
      final lockLine = c.device.locked
          ? 'Your ${c.device.type.noun} is locked — pay now to unlock it right away.'
          : 'Pay now to avoid your ${c.device.type.noun} being locked.';
      return 'Hi ${c.firstName}, your EMI of $amount was due on $due. $lockLine';
    }
    return 'Hi ${c.firstName}, a reminder that your EMI of $amount is due on $due. Pay at ${store.profile.name} or online.';
  }

  Future<void> _send() async {
    setState(() => busy = true);
    try {
      await store.sendReminder(c, template: template, language: language, playAudio: audio);
      if (!mounted) return;
      showToast(context, AppLocalizations.of(context).dtReminderSent.replaceAll('%phone%', c.phone));
      Navigator.of(context).pop();
    } on AppError catch (e) {
      if (mounted) showToast(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final overdue = c.status(store.now) == CustomerStatus.overdue;
    return AppScreen(
      title: l.dtReminderTitle,
      bottom: PrimaryButton(label: l.dtSendWhatsApp, icon: Icons.send_rounded, busy: busy, onPressed: _send),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          AppCard(
            child: Row(
              children: [
                InitialsAvatar(initials: c.initials, index: c.avatar),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      Text(l.dtSentSoFar.replaceAll('%phone%', c.phone).replaceAll('%n%', '${c.remindersSent}'), style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(l.dtMessage, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.ink2)),
          const SizedBox(height: 8),
          OptionCard(title: l.dtTplReminder, subtitle: l.dtTplReminderSub, selected: template == 'reminder', onTap: () => setState(() => template = 'reminder')),
          const SizedBox(height: 8),
          OptionCard(
            title: l.dtTplOverdue,
            subtitle: overdue ? l.dtTplOverdueSub1 : l.dtTplOverdueSub2,
            selected: template == 'overdue',
            onTap: overdue ? () => setState(() => template = 'overdue') : null,
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Row(
              children: [
                const SoftIcon(Icons.volume_up_outlined, SoftTone.purple),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.dtAudioTitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      Text(l.dtAudioSub, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                    ],
                  ),
                ),
                AppToggle(value: audio, label: l.dtAudioTitle, onChanged: c.device.type == DeviceType.tv ? null : (v) => setState(() => audio = v)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(l.dtLanguage, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.ink2)),
          const SizedBox(height: 8),
          Segmented<String>(options: const ['English', 'Kannada', 'Hindi'], value: language, onChanged: (v) => setState(() => language = v)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFE7F7F0), borderRadius: BorderRadius.circular(14)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.dtPreview.replaceAll('%lang%', language), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.ok)),
                const SizedBox(height: 6),
                Text(_preview(), style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.ink)),
                if (language != 'English')
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    // TODO(api): the server sends the approved WhatsApp template in this language.
                    child: Text(l.dtTemplateNote, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
