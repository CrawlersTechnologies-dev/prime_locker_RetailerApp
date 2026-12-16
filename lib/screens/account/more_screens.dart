import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/sheets.dart';
import '../../widgets/ui.dart';
import '../shell.dart';

// =====================================================================
// R-24 · More (Account tab)
// =====================================================================

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final ok = await confirmSheet(context, title: l.signOutQ, message: l.signOutMsg, confirmLabel: l.signOut, danger: true);
    if (!ok || !context.mounted) return;
    store.signOut();
    shellTab.value = ShellTabs.home;
    Navigator.of(context).pushNamedAndRemoveUntil(Routes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l = AppLocalizations.of(context);
        final p = store.profile;
        final dues = store.overdueCustomers.fold<int>(0, (s, c) => s + c.overdueAmount(store.now));
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  // Dark profile card (client reference).
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0D294A), AppColors.navy]),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: AppShadows.strong,
                    ),
                    child: Stack(
                      children: [
                        const Positioned(right: 0, top: 0, width: 200, height: 150, child: IgnorePointer(child: CustomPaint(painter: RingsPainter(center: Offset(390, -10), faint: true)))),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 10, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 54,
                                    height: 54,
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppGradients.gold),
                                    child: Text(initialsOf(p.name), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.navy)),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(p.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.white)),
                                        Text('${l.roleRetailer} · ${p.owner}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppColors.goldLight)),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: l.signOut,
                                    onPressed: () => _signOut(context),
                                    style: IconButton.styleFrom(backgroundColor: const Color(0x1FFFFFFF)),
                                    icon: const Icon(Icons.logout_rounded, color: AppColors.white, size: 20),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _Pill(icon: Icons.verified_rounded, text: l.statusActive, bg: const Color(0xFFDCF5E8), fg: AppColors.ok),
                                  _Pill(icon: Icons.vpn_key_rounded, text: '${store.keysLeft} ${l.keysLeftSuffix}', bg: const Color(0x33D4A537), fg: AppColors.goldLight),
                                  _Pill(icon: Icons.storefront_rounded, text: l.acctStoreDetails, bg: const Color(0x1FFFFFFF), fg: AppColors.white, onTap: () => Navigator.of(context).pushNamed(Routes.storeDetails)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Key numbers (client reference: keys, wallet, pending dues).
                  GroupCard(
                    children: [
                      ListRow(
                        title: l.acctKeysForActivation,
                        leading: const SoftIcon(Icons.vpn_key_rounded, SoftTone.gold, size: 40),
                        trailing: Text('${store.keysLeft}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                        onTap: () => Navigator.of(context).pushNamed(Routes.keys),
                      ),
                      ListRow(
                        title: l.acctWallet,
                        subtitle: l.acctWalletSub,
                        leading: const SoftIcon(Icons.savings_rounded, SoftTone.green, size: 40),
                        showChevron: true,
                        onTap: () => Navigator.of(context).pushNamed(Routes.wallet),
                      ),
                      ListRow(
                        title: l.acctPendingDues,
                        leading: const SoftIcon(Icons.error_outline_rounded, SoftTone.red, size: 40),
                        trailing: Text(inr(dues), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.bad)),
                        onTap: () => Navigator.of(context).pushNamed(Routes.emi),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SectionHeader(l.acctControls),
                  const SizedBox(height: 8),
                  GroupCard(
                    children: [
                      ListRow(
                        title: l.acctStoreDetails,
                        subtitle: l.acctStoreDetailsSub,
                        leading: const SoftIcon(Icons.storefront_outlined, SoftTone.blue, size: 40),
                        showChevron: true,
                        onTap: () => Navigator.of(context).pushNamed(Routes.storeDetails),
                      ),
                      ListRow(
                        title: l.acctBankDetails,
                        subtitle: l.acctBankDetailsSub,
                        leading: const SoftIcon(Icons.account_balance_rounded, SoftTone.gold, size: 40),
                        showChevron: true,
                        onTap: () => Navigator.of(context).pushNamed(Routes.bankDetails),
                      ),
                      ListRow(
                        title: l.acctCollections,
                        subtitle: l.acctCollectionsSub,
                        leading: const SoftIcon(Icons.payments_outlined, SoftTone.green, size: 40),
                        showChevron: true,
                        onTap: () => Navigator.of(context).pushNamed(Routes.emi),
                      ),
                      ListRow(
                        title: l.acctMpin,
                        subtitle: l.acctMpinSub,
                        leading: const SoftIcon(Icons.password_rounded, SoftTone.blue, size: 40),
                        showChevron: true,
                        onTap: () => Navigator.of(context).pushNamed(Routes.mpinSetup),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  GroupCard(
                    children: [
                      ListRow(
                        title: l.settings,
                        subtitle: l.acctSettingsSub,
                        leading: const SoftIcon(Icons.settings_outlined, SoftTone.blue, size: 40),
                        showChevron: true,
                        onTap: () => Navigator.of(context).pushNamed(Routes.settings),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  GroupCard(
                    children: [
                      ListRow(
                        title: l.acctAgreement,
                        subtitle: l.acctAgreementSub,
                        leading: const SoftIcon(Icons.handshake_outlined, SoftTone.green, size: 40),
                        showChevron: true,
                        onTap: () => Navigator.of(context).pushNamed(Routes.legal, arguments: 'agreement'),
                      ),
                      ListRow(
                        title: l.acctTerms,
                        subtitle: l.acctTermsSub,
                        leading: const SoftIcon(Icons.gavel_rounded, SoftTone.blue, size: 40),
                        showChevron: true,
                        onTap: () => Navigator.of(context).pushNamed(Routes.legal, arguments: 'terms'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  GroupCard(
                    children: [
                      ListRow(
                        title: l.signOut,
                        titleColor: AppColors.bad,
                        leading: const SoftIcon(Icons.logout_rounded, SoftTone.red, size: 40),
                        onTap: () => _signOut(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Center(child: Text('Version 2.12.2 (build 37)', style: TextStyle(fontSize: 12, color: AppColors.faint))),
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
// R-25 · Settings
// =====================================================================

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l = AppLocalizations.of(context);
        return AppScreen(
          title: l.settings,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              SectionLabel(l.setNotifyAbout),
              GroupCard(
                children: [
                  ListRow(
                    title: l.setPaymentsReceived,
                    trailing: AppToggle(value: store.notifyPayments, label: l.setPaymentsReceived, onChanged: (v) => store.updateSettings((s) => s.notifyPayments = v)),
                  ),
                  ListRow(
                    title: l.setPhonesLocked,
                    trailing: AppToggle(value: store.notifyLocks, label: l.setPhonesLocked, onChanged: (v) => store.updateSettings((s) => s.notifyLocks = v)),
                  ),
                  ListRow(
                    title: l.setSimAlerts,
                    trailing: AppToggle(value: store.notifyAlerts, label: l.setSimAlerts, onChanged: (v) => store.updateSettings((s) => s.notifyAlerts = v)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SectionLabel(l.appLanguage),
              GroupCard(
                children: [
                  ListRow(
                    title: store.language,
                    subtitle: l.chooseLanguage,
                    leading: const SoftIcon(Icons.language, SoftTone.blue),
                    showChevron: true,
                    onTap: () => Navigator.of(context).pushNamed(Routes.language),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SectionLabel(l.security),
              GroupCard(
                children: [
                  ListRow(
                    title: l.setFingerprint,
                    subtitle: l.setFingerprintSub,
                    leading: const SoftIcon(Icons.fingerprint, SoftTone.purple),
                    // TODO: use the local_auth package to check the fingerprint on open.
                    trailing: AppToggle(value: store.fingerprint, label: l.setFingerprint, onChanged: (v) => store.updateSettings((s) => s.fingerprint = v)),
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

// =====================================================================
// Store details (no design yet — read-only summary)
// =====================================================================

class StoreDetailsScreen extends StatelessWidget {
  const StoreDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = store.profile;
    final l = AppLocalizations.of(context);
    return AppScreen(
      title: l.acctStoreDetails,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                KeyValueRow(l.fieldStore, p.name),
                KeyValueRow(l.fieldOwner, p.owner),
                KeyValueRow(l.fieldMobileLogin, p.mobile),
                KeyValueRow(l.fieldCity, p.city),
                KeyValueRow(l.fieldKeysComeFrom, p.parentName, last: true),
              ],
            ),
          ),
          const SizedBox(height: 14),
          NoteBox(
            tone: Tone.info,
            icon: Icons.info_outline_rounded,
            text: l.storeDetailsNote,
          ),
        ],
      ),
    );
  }
}

/// Small rounded label on the profile card ("Active", "24 keys left").
class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text, required this.bg, required this.fg, this.onTap});

  final IconData icon;
  final String text;
  final Color bg;
  final Color fg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 5),
            Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg)),
          ],
        ),
      ),
    );
  }
}
