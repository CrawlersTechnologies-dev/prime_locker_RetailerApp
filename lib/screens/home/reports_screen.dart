import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../l10n/app_localizations.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../widgets/ui.dart';

/// Reports (opened from Home; no design). This month's numbers from the store's own data.
// TODO(api): GET /retailer/reports?month=YYYY-MM, with date range and download as PDF/Excel.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l = AppLocalizations.of(context);
        final now = store.now;
        final money = store.monthCollection;
        final overdue = store.overdueCustomers;
        final overdueAmount = overdue.fold<int>(0, (s, c) => s + c.overdueAmount(now));
        final monthPayments = store.payments.where((p) => p.at.year == now.year && p.at.month == now.month).toList();
        final received = monthPayments.where((p) => !p.isDownPayment).fold<int>(0, (s, p) => s + p.amount);
        final downs = monthPayments.where((p) => p.isDownPayment).fold<int>(0, (s, p) => s + p.amount);
        final lateFees = monthPayments.fold<int>(0, (s, p) => s + p.lateFee);
        final devices = store.customers.where((c) => !c.device.released).map((c) => c.device).toList();
        final online = devices.where((d) => d.online).length;
        final locked = devices.where((d) => d.locked).length;
        final alerts = devices.where((d) => d.alert != null).length;
        final enrolled = store.customers.where((c) => c.since.year == now.year && c.since.month == now.month).length;

        return AppScreen(
          title: l.homeReports,
          subtitle: '${monthName(now)} ${now.year}',
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              SectionHeader(l.repCollections),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _Kpi(label: l.repCollected, value: inrShort(money.collected), sub: l.repOfDue.replaceAll('%amount%', inrShort(money.due)).replaceAll('%pct%', '${money.percent}'), color: AppColors.ok)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Kpi(
                      label: l.statusOverdue,
                      value: inrShort(overdueAmount),
                      sub: (overdue.length == 1 ? l.repCustomersOne : l.repCustomersMany).replaceAll('%n%', '${overdue.length}'),
                      color: AppColors.bad,
                      onTap: () => Navigator.of(context).pushNamed(Routes.emi),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Column(
                  children: [
                    KeyValueRow(l.repPaymentsRecorded, '${monthPayments.length}'),
                    KeyValueRow(l.repEmiReceived, inr(received)),
                    KeyValueRow(l.repDownPayments, inr(downs)),
                    KeyValueRow(l.repLateFees, inr(lateFees), last: true),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SectionHeader(l.navDevices),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _Kpi(label: l.homeActiveDevices, value: '${devices.length}', sub: l.repOnline.replaceAll('%n%', '$online'), color: AppColors.navyLight)),
                  const SizedBox(width: 10),
                  Expanded(child: _Kpi(label: l.statusLocked, value: '$locked', sub: l.repWithAlerts.replaceAll('%n%', '$alerts'), color: AppColors.warn)),
                ],
              ),
              const SizedBox(height: 20),
              SectionHeader(l.repEnrolKeys),
              const SizedBox(height: 8),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Column(
                  children: [
                    KeyValueRow(l.repNewCustomers, '$enrolled'),
                    KeyValueRow(l.repKeysUsed, '${store.keysUsedThisMonth}'),
                    KeyValueRow(l.homeKeysLeft, '${store.keysLeft}', last: true),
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

class _Kpi extends StatelessWidget {
  const _Kpi({required this.label, required this.value, required this.sub, required this.color, this.onTap});

  final String label;
  final String value;
  final String sub;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AppColors.muted))),
            ],
          ),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ],
      ),
    );
  }
}
