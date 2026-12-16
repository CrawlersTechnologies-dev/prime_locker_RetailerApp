import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../data/app_store.dart';
import '../../widgets/brand.dart';

/// Account → Retailer agreement / Terms & conditions.
///
/// The wording below is a starting draft for the client's legal team to confirm or replace.
/// Keep each section short and plain; retailers read this on a phone.
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.kind});

  /// 'agreement' or 'terms'.
  final String kind;

  static const _updated = '4 November 2026';

  static const _agreement = <(String, String)>[
    ('About this agreement', 'This agreement is between Prime Locker Pro and you, the retailer, for using the Prime Locker Retailer app to sell phones on EMI and manage the EMI lock on those phones.'),
    ('Enrolment keys', 'One enrolment key is used for each phone you add. Keys are given to you by your distributor and are separate for Android, iOS and DLC phones. Used keys can’t be returned.'),
    ('Customer consent', 'Before adding a customer, you must explain the EMI plan and the phone lock to them, take their photo and signature in the app, and get their agreement. Add only the customer’s correct name, mobile number and IMEI.'),
    ('Locking phones', 'Lock a phone only when an EMI is overdue, or with the customer’s agreement. Emergency calls always work on a locked phone. Unlock the phone as soon as the dues are paid.'),
    ('Payments', 'Record every payment you collect in the app the same day and give the customer a receipt. Online payments made in the customer app are recorded automatically.'),
    ('Customer data', 'Use customer details only for their EMI. Don’t share them with anyone else, and don’t take screenshots of customer data outside the app.'),
    ('After the last EMI', 'When the last EMI is paid, the lock is removed from the phone and the phone fully belongs to the customer.'),
    ('Ending the agreement', 'Prime Locker Pro can suspend your account if this agreement is broken, for example locking a phone without dues or sharing customer data. Phones already enrolled stay managed until their EMI ends.'),
  ];

  static const _terms = <(String, String)>[
    ('Using the app', 'The Prime Locker Retailer app is for registered retailers only. Keep your password private; you are responsible for everything done from your account.'),
    ('Fair use', 'Use the lock, reminders and siren only to collect genuine EMI dues. Don’t use them to threaten, embarrass or harass a customer.'),
    ('Not allowed', 'Adding customers without their consent, entering wrong IMEI numbers, changing customer details after activation, or trying to remove the lock from a phone with dues.'),
    ('Service', 'We work to keep the app and the phone locks running at all times, but locks need the phone to be online and may be delayed by network or phone issues.'),
    ('Liability', 'Prime Locker Pro is not responsible for loss caused by wrong details entered by the retailer, or by misuse of the lock features.'),
    ('Changes', 'These terms may be updated. The app shows the latest version here, with the date it was last updated.'),
    ('Contact', 'For questions about these terms, use Help & support in the app.'),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final agreement = kind == 'agreement';
    return BrandScaffold(
      title: agreement ? l.acctAgreement : l.acctTerms,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
        children: [
          GoldCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            // Terms set by the admin (Settings) win; the draft shows until they're set.
            child: agreement ? _sections(_agreement, l) : FutureBuilder<(String, DateTime?)?>(
              future: store.retailerTerms().catchError((_) => null),
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const SizedBox(height: 160, child: Center(child: CircularProgressIndicator(color: Brand.gold)));
                }
                final t = snap.data;
                if (t == null) return _sections(_terms, l);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (t.$2 != null) Text(l.legalLastUpdated.replaceAll('%date%', shortDate(t.$2!)), style: const TextStyle(fontSize: 13, color: Brand.sub)),
                    const SizedBox(height: 12),
                    SelectableText(t.$1, style: const TextStyle(fontSize: 14.5, height: 1.5, color: Colors.white)),
                    const SizedBox(height: 16),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _sections(List<(String, String)> sections, AppLocalizations l) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.legalLastUpdated.replaceAll('%date%', _updated), style: const TextStyle(fontSize: 13, color: Brand.sub)),
          const SizedBox(height: 12),
          for (final (i, (title, text)) in sections.indexed) ...[
            Text('${i + 1}. $title', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Brand.gold)),
            const SizedBox(height: 6),
            Text(text, style: const TextStyle(fontSize: 14.5, height: 1.5, color: Colors.white)),
            const SizedBox(height: 16),
          ],
        ],
      );
}
