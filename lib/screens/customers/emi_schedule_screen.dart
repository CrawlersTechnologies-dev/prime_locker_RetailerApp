import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../widgets/ui.dart';

/// R-17 · EMI schedule
class EmiScheduleScreen extends StatefulWidget {
  const EmiScheduleScreen({super.key, required this.customerId});

  final String customerId;

  @override
  State<EmiScheduleScreen> createState() => _EmiScheduleScreenState();
}

class _EmiScheduleScreenState extends State<EmiScheduleScreen> {
  @override
  void initState() {
    super.initState();
    // Pull the exact schedule (precise paid dates) now that the user has opened this screen.
    // Startup doesn't fetch it, so this is where the real installment dates fill in.
    store.ensureSchedule(widget.customerId);
  }

  static (String, Tone) _label(InstallmentStatus s, AppLocalizations l) => switch (s) {
        InstallmentStatus.paid => (l.cdStatusPaid, Tone.ok),
        InstallmentStatus.paidLate => (l.schLate, Tone.warn),
        InstallmentStatus.overdue => (l.statusOverdue, Tone.bad),
        InstallmentStatus.upcoming => (l.schUpcoming, Tone.mute),
      };

  @override
  Widget build(BuildContext context) {
    final customerId = widget.customerId;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l = AppLocalizations.of(context);
        final now = store.now;
        final c = store.customer(customerId);
        final e = c.emi;
        final rows = e.schedule(now);
        return AppScreen(
          title: l.schTitle,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text('${c.name} · ${c.device.model}', style: const TextStyle(fontSize: 14, color: AppColors.muted)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(gradient: AppGradients.collection, borderRadius: BorderRadius.circular(18)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.schLeft.replaceAll('%amount%', inr(e.outstanding)), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.white)),
                          Text(l.schPaidMonthly.replaceAll('%paid%', '${e.paidCount}').replaceAll('%total%', '${e.months}').replaceAll('%amount%', inr(e.amount)), style: const TextStyle(fontSize: 13, color: Color(0xFFB9C6DA))),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 54,
                      height: 54,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: e.paidCount / e.months,
                            strokeWidth: 5,
                            backgroundColor: const Color(0x24FFFFFF),
                            color: AppColors.gold,
                          ),
                          Text('${(e.paidCount * 100 / e.months).round()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.white)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GroupCard(
                children: [
                  for (final i in rows)
                    Container(
                      color: i.status == InstallmentStatus.overdue ? const Color(0xFFFFF5F5) : null,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          SizedBox(width: 28, child: Text('${i.n}', style: const TextStyle(fontSize: 14, color: AppColors.muted))),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(shortDate(i.due), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                                if (i.paidOn != null)
                                  Text(l.schPaidOn.replaceAll('%date%', dayMonth(i.paidOn!)), style: const TextStyle(fontSize: 12, color: AppColors.muted))
                                else if (i.lateFee > 0)
                                  Text(l.schLateFee.replaceAll('%amount%', inr(i.lateFee)), style: const TextStyle(fontSize: 12, color: AppColors.bad)),
                              ],
                            ),
                          ),
                          Text(inr(i.amount), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(width: 10),
                          SizedBox(width: 92, child: Align(alignment: Alignment.centerRight, child: StatusBadge(_label(i.status, l).$1, _label(i.status, l).$2))),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
