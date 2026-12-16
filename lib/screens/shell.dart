import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../data/app_store.dart';
import '../l10n/app_localizations.dart';
import '../widgets/sheets.dart';
import 'account/more_screens.dart';
import 'account/support_screens.dart';
import 'customers/customers_screen.dart';
import 'home/customer_qr_screen.dart';
import 'home/home_screen.dart';

/// Which tab is showing. Screens can switch tabs, e.g. Home → "Total devices" → Devices.
final shellTab = ValueNotifier<int>(0);

class ShellTabs {
  static const home = 0;
  static const customers = 1;
  /// Customer QR (replaced the Devices tab; Devices opens from Home → Device Ecosystem).
  static const qr = 2;
  static const support = 3;
  static const more = 4;
}

/// Bottom tab bar: Home · Customers · Customer QR · Support · Account (client home design).
class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: shellTab,
      builder: (context, tab, _) => Scaffold(
        backgroundColor: AppColors.bg,
        drawer: const AppDrawer(),
        body: IndexedStack(
          index: tab,
          children: const [
            HomeScreen(),
            CustomersScreen(),
            CustomerQrScreen(asTab: true),
            SupportScreen(asTab: true),
            MoreScreen(),
          ],
        ),
        bottomNavigationBar: _TabBar(current: tab),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    final l = AppLocalizations.of(context);
    return Container(
      height: 68 + bottom,
      padding: EdgeInsets.only(bottom: bottom),
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppColors.navyLight, AppColors.navy]),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [BoxShadow(color: Color(0x3307182E), blurRadius: 20, offset: Offset(0, -6))],
      ),
      child: Row(
        children: [
          _item(Icons.home_outlined, Icons.home_rounded, l.navHome, ShellTabs.home),
          _item(Icons.people_alt_outlined, Icons.people_alt_rounded, l.navCustomers, ShellTabs.customers),
          _item(Icons.qr_code_2_outlined, Icons.qr_code_2_rounded, l.navCustomerQr, ShellTabs.qr),
          _item(Icons.headset_mic_outlined, Icons.headset_mic_rounded, l.navSupport, ShellTabs.support),
          _item(Icons.person_outline_rounded, Icons.person_rounded, l.navAccount, ShellTabs.more),
        ],
      ),
    );
  }

  Widget _item(IconData icon, IconData activeIcon, String label, int index) {
    final active = index == current;
    final color = active ? AppColors.gold : const Color(0xFFA9B6CB);
    return Expanded(
      child: Semantics(
        selected: active,
        button: true,
        label: label,
        child: InkWell(
          onTap: () => shellTab.value = index,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(active ? activeIcon : icon, size: 25, color: color),
              const SizedBox(height: 3),
              Text(label, style: TextStyle(fontSize: 12, fontWeight: active ? FontWeight.w700 : FontWeight.w500, color: color)),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: active ? 30 : 0,
                height: 3,
                decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(2)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Side menu opened from the ☰ button on Home.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    void tab(int i) {
      Navigator.of(context).pop();
      shellTab.value = i;
    }

    void open(String route) {
      Navigator.of(context).pop();
      Navigator.of(context).pushNamed(route);
    }

    Future<void> signOut() async {
      Navigator.of(context).pop();
      final ok = await confirmSheet(context, title: 'Sign out?', message: 'You’ll need your mobile number or username to sign in again.', confirmLabel: 'Sign out', danger: true);
      if (!ok || !context.mounted) return;
      store.signOut();
      shellTab.value = ShellTabs.home;
      Navigator.of(context).pushNamedAndRemoveUntil(Routes.login, (_) => false);
    }

    Widget row(IconData icon, String label, VoidCallback onTap, {Color? color}) => ListTile(
          leading: Icon(icon, color: color ?? AppColors.navy),
          title: Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: color ?? AppColors.ink)),
          onTap: onTap,
        );

    final p = store.profile;
    return Drawer(
      backgroundColor: AppColors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 20),
            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.navyLight, AppColors.navy])),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset('assets/images/prime-locker-pro-mark.png', width: 48, height: 46, fit: BoxFit.cover),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.white)),
                      Text('${p.owner} · ${p.city}', style: const TextStyle(fontSize: 13, color: AppColors.goldLight)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          row(Icons.home_outlined, 'Home', () => tab(ShellTabs.home)),
          row(Icons.people_alt_outlined, 'Customers', () => tab(ShellTabs.customers)),
          row(Icons.phone_android_outlined, 'Devices', () => open(Routes.devices)),
          row(Icons.qr_code_2_outlined, 'Customer QR', () => tab(ShellTabs.qr)),
          row(Icons.calendar_month_outlined, 'EMI & collections', () => open(Routes.emi)),
          row(Icons.bar_chart_rounded, 'Reports', () => open(Routes.reports)),
          row(Icons.vpn_key_outlined, 'Key wallet', () => open(Routes.keys)),
          row(Icons.notifications_none_rounded, 'Notifications', () => open(Routes.notifications)),
          row(Icons.headset_mic_outlined, 'Support', () => tab(ShellTabs.support)),
          row(Icons.settings_outlined, 'Settings', () => open(Routes.settings)),
          const Divider(),
          row(Icons.logout_rounded, 'Sign out', signOut, color: AppColors.bad),
        ],
      ),
    );
  }
}
