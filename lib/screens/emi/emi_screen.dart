import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../l10n/app_localizations.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../widgets/ui.dart';

enum _Bucket { overdue, week, later }

/// R-16 · EMI collections (tab)
class EmiScreen extends StatefulWidget {
  const EmiScreen({super.key, this.asTab = false});

  /// Inside the shell (no back button, no own Scaffold).
  final bool asTab;

  @override
  State<EmiScreen> createState() => _EmiScreenState();
}

class _EmiScreenState extends State<EmiScreen> {
  _Bucket bucket = _Bucket.overdue;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l = AppLocalizations.of(context);
        final now = store.now;
        final overdue = store.overdueCustomers;
        final week = store.dueThisWeek;
        final later = store.dueLater;
        final overdueTotal = overdue.fold<int>(0, (s, c) => s + c.overdueAmount(now));
        final weekTotal = week.fold<int>(0, (s, c) => s + c.nextUnpaid(now)!.amount);
        final list = switch (bucket) {
          _Bucket.overdue => overdue,
          _Bucket.week => week,
          _Bucket.later => later,
        };

        final page = Stack(
          children: [
            SafeArea(
              top: false,
              bottom: false,
              child: Column(
                children: [
                  TopBar(title: l.authFeatEmi, subtitle: l.emiSubtitle, leadingIcon: widget.asTab ? Icons.calendar_month_rounded : null, showBack: !widget.asTab),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
                    child: DarkCard(
                      icon: Icons.account_balance_wallet_rounded,
                      title: l.emiCollections,
                      subtitle: l.emiTapBox,
                      child: DarkStatRow(
                        children: [
                          DarkStat(
                            label: l.emiOverdueN.replaceAll('%n%', '${overdue.length}'),
                            value: inrShort(overdueTotal),
                            color: const Color(0xFFFF5A5F),
                            selected: bucket == _Bucket.overdue,
                            onTap: () => setState(() => bucket = _Bucket.overdue),
                          ),
                          DarkStat(
                            label: l.emiThisWeekN.replaceAll('%n%', '${week.length}'),
                            value: inrShort(weekTotal),
                            color: const Color(0xFFFFB547),
                            selected: bucket == _Bucket.week,
                            onTap: () => setState(() => bucket = _Bucket.week),
                          ),
                          DarkStat(
                            label: l.emiLater,
                            value: '${later.length}',
                            color: const Color(0xFF3DDC84),
                            selected: bucket == _Bucket.later,
                            onTap: () => setState(() => bucket = _Bucket.later),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: list.isEmpty
                        ? EmptyState(
                            icon: Icons.calendar_month_outlined,
                            title: bucket == _Bucket.overdue ? l.emiNothingOverdue : l.emiNothingDue,
                            message: bucket == _Bucket.overdue ? l.emiPaidUp : l.emiNoInstall,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                            itemCount: list.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (_, i) => _DueRow(customer: list[i], now: now, overdue: bucket == _Bucket.overdue),
                          ),
                  ),
                ],
              ),
            ),
          ],
        );
        return widget.asTab ? page : Scaffold(body: page);
      },
    );
  }
}

class _DueRow extends StatelessWidget {
  const _DueRow({required this.customer, required this.now, required this.overdue});

  final Customer customer;
  final DateTime now;
  final bool overdue;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = customer;
    final next = c.nextUnpaid(now)!;
    final amount = overdue ? c.overdueAmount(now) : next.amount;
    String line;
    if (overdue) {
      final d = c.daysLate(now);
      line = (d == 1 ? l.emiDaysLateOne : l.emiDaysLateMany).replaceAll('%n%', '$d') + (c.device.locked ? l.emiLockedSuffix : '');
    } else {
      final d = daysBetween(now, next.due);
      line = d == 0 ? l.emiDueToday : d == 1 ? l.emiDueTomorrow : l.emiDueOn.replaceAll('%date%', dayMonth(next.due));
    }
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: () => Navigator.of(context).pushNamed(Routes.customer, arguments: c.id),
      child: Row(
        children: [
          InitialsAvatar(initials: c.initials, index: c.avatar),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${c.name} · ${inr(amount)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                Text(line, style: TextStyle(fontSize: 12, color: overdue ? AppColors.bad : AppColors.muted)),
              ],
            ),
          ),
          SmallButton(label: l.ddCollect, onPressed: () => Navigator.of(context).pushNamed(Routes.payment, arguments: c.id)),
        ],
      ),
    );
  }
}
