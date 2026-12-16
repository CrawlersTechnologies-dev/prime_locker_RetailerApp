import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../widgets/ui.dart';

/// R-21 · Notifications
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l = AppLocalizations.of(context);
        final today = store.notifications.where((n) => n.today).toList();
        final earlier = store.notifications.where((n) => !n.today).toList();
        return AppScreen(
          title: l.homeNotifications,
          trailing: TextButton(
            onPressed: store.hasUnread ? store.markAllRead : null,
            child: Text(l.notifMarkAllRead, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
          body: store.notifications.isEmpty
              ? EmptyState(icon: Icons.notifications_none_rounded, title: l.notifEmpty, message: l.notifEmptySub)
              : ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    if (today.isNotEmpty) _Group(l.notifToday),
                    for (final n in today) _Item(n),
                    if (earlier.isNotEmpty) _Group(l.notifEarlier),
                    for (final n in earlier) _Item(n),
                  ],
                ),
        );
      },
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
        child: Text(label.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1, color: AppColors.muted)),
      );
}

class _Item extends StatelessWidget {
  const _Item(this.n);
  final AppNotification n;

  @override
  Widget build(BuildContext context) {
    final c = toneColors(n.tone);
    return Container(
      color: n.unread ? const Color(0xFFF2F8FF) : null,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SoftIcon(n.icon, SoftTone(c.bg, c.fg), size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(n.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(n.body, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.ink2)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(n.time, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              if (n.unread)
                Container(margin: const EdgeInsets.only(top: 6), width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.blue, shape: BoxShape.circle)),
            ],
          ),
        ],
      ),
    );
  }
}
