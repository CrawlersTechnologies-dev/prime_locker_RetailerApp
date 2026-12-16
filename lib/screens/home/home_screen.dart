import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/api_client.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../l10n/app_localizations.dart';
import '../../data/mock_seed.dart' show mockBanners;
import '../../data/models.dart';
import '../../widgets/brand.dart' show brandSnack;
import '../../widgets/sheets.dart';
import '../../widgets/ui.dart';
import '../../widgets/eco.dart';
import '../customers/customers_screen.dart' show customersFilterRequest;
import '../shell.dart';

// Platform colours from the client's home design.
/// Device counts for one platform: Android (MDM), iOS or DLC Locker.
class _Platform {
  _Platform(this.type, List<Device> all) : devices = all.where((d) => d.eco == type).toList();

  final EcoPlatform type;
  final List<Device> devices;

  int get total => devices.length;
  int get online => devices.where((d) => d.online).length;

  String get name => EcoStyle.name(type);
  Color get color => EcoStyle.color(type);
  IconData get icon => EcoStyle.icon(type);
}

/// R-02 · Retailer home (layout from the client's home design).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final now = store.now;
        final l = AppLocalizations.of(context);
        _maybeShowOffer(context);
        // Count every device, including uninstalled/released ones, in the home totals (#5).
        final devices = store.customers.map((c) => c.device).toList();
        final platforms = [for (final t in EcoPlatform.values) _Platform(t, devices)];
        final overdue = store.overdueCustomers;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: RefreshIndicator(
            color: AppColors.navy,
            onRefresh: store.refresh,
            child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 28),
            children: [
              _Header(unread: store.hasUnread),
              if (store.loading && store.customers.isEmpty)
                const LinearProgressIndicator(minHeight: 2, color: AppColors.gold, backgroundColor: Color(0x22FFFFFF)),
              if (store.loadError != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                  child: NoteBox(tone: Tone.bad, icon: Icons.cloud_off_rounded, text: l.homeLoadError),
                ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _EcosystemCard(platforms: platforms, total: devices.length),
                    const SizedBox(height: 14),
                    _StatsGrid(devices: devices.length, keys: store.keysLeft, uninstalled: store.customers.where((c) => c.device.released).length, pendingEmi: overdue.length),
                    const SizedBox(height: 14),
                    const _Banners(),
                    const SizedBox(height: 6),
                    SectionHeader(
                      l.homeNeedsAttention,
                      action: overdue.isEmpty ? null : '${l.homeSeeAll} ${overdue.length}',
                      onAction: () => Navigator.of(context).pushNamed(Routes.emi),
                    ),
                    const SizedBox(height: 8),
                    if (overdue.isEmpty)
                      NoteBox(tone: Tone.ok, icon: Icons.check_circle_outline_rounded, text: l.homeNoOverdue),
                    for (final c in overdue.take(3)) ...[
                      _AttentionRow(customer: c, now: now),
                      const SizedBox(height: 10),
                    ],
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

// =====================================================================
// Header: ☰ · PRIME LOCKER PRO logo · bell · profile
// =====================================================================

class _Header extends StatelessWidget {
  const _Header({required this.unread});

  final bool unread;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final l = AppLocalizations.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.navyLight, AppColors.navy]),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Stack(
        children: [
          // Gold light streak from the design.
          Positioned(
            right: 40,
            top: -30,
            child: Transform.rotate(
              angle: -0.55,
              child: Container(
                width: 3,
                height: 170,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00D8AA36), Color(0xCCD8AA36), Color(0x00D8AA36)]),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(6, top + 6, 10, 16),
            child: Row(
              children: [
                IconButton(
                  tooltip: l.homeMenu,
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  icon: const Icon(Icons.menu_rounded, color: AppColors.white, size: 28),
                ),
                const SizedBox(width: 2),
                const Expanded(child: _Logo()),
                _CircleIcon(
                  icon: Icons.notifications_none_rounded,
                  label: unread ? l.homeNotificationsUnread : l.homeNotifications,
                  dot: unread,
                  onTap: () => Navigator.of(context).pushNamed(Routes.notifications),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shield mark + "PRIME LOCKER [PRO]" + "SECURE • MANAGE • CONTROL".
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Prime Locker Pro',
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/prime-locker-pro-mark.png', width: 42, height: 40, fit: BoxFit.contain),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('PRIME', style: TextStyle(fontSize: 22, height: 1.0, fontWeight: FontWeight.w900, letterSpacing: 1.2, color: AppColors.white)),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), border: Border.all(color: AppColors.gold, width: 1.5)),
                      child: const Text('PRO', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.gold, letterSpacing: 0.5)),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                const Text('L O C K E R', style: TextStyle(fontSize: 11, height: 1.1, fontWeight: FontWeight.w700, letterSpacing: 2, color: AppColors.gold)),
                const SizedBox(height: 3),
                const Text('SECURE  •  MANAGE  •  CONTROL', style: TextStyle(fontSize: 7.5, letterSpacing: 1.2, fontWeight: FontWeight.w500, color: Color(0xCCFFFFFF))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({required this.icon, required this.label, required this.onTap, this.dot = false, this.outlined = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool dot;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(shape: BoxShape.circle, border: outlined ? Border.all(color: AppColors.white, width: 2) : null),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, color: AppColors.white, size: outlined ? 24 : 27),
              if (dot)
                Positioned(
                  top: 7,
                  right: 9,
                  child: Container(width: 9, height: 9, decoration: const BoxDecoration(color: Color(0xFFFF3B3B), shape: BoxShape.circle)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// Dark cards: Device Ecosystem, Device Management
// =====================================================================

BoxDecoration _darkCard() => BoxDecoration(
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.navyLight, AppColors.navy]),
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [BoxShadow(color: Color(0x3307182E), blurRadius: 18, offset: Offset(0, 8))],
    );

class _DarkCardTitle extends StatelessWidget {
  const _DarkCardTitle({required this.icon, required this.title, required this.subtitle, this.trailing});

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(color: const Color(0x14FFFFFF), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0x1FFFFFFF))),
          child: Icon(icon, color: AppColors.gold, size: 24),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(title, maxLines: 1, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.white)),
              ),
              Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: Color(0xFFB9C6DA))),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}

class _EcosystemCard extends StatelessWidget {
  const _EcosystemCard({required this.platforms, required this.total});

  final List<_Platform> platforms;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    void devices([EcoPlatform? p]) => Navigator.of(context).pushNamed(Routes.devices, arguments: p);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _darkCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DarkCardTitle(
            icon: Icons.layers_rounded,
            title: l.homeDeviceEcosystem,
            subtitle: l.homeEcosystemSubtitle,
            trailing: _GlassButton(
              onTap: devices,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.homeTotalDevices, style: const TextStyle(fontSize: 11.5, color: Color(0xFFB9C6DA))),
                  Text('$total', style: const TextStyle(fontSize: 24, height: 1.15, fontWeight: FontWeight.w800, color: AppColors.gold)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final p in platforms) ...[
                if (p != platforms.first) const SizedBox(width: 8),
                Expanded(child: _PlatformTile(p: p, onTap: () => devices(p.type))),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Outlined translucent box on the dark cards ("Total Devices 65 ›", "View All ›").
class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x0FFFFFFF),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0x40FFFFFF))),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [child, const SizedBox(width: 6), const Icon(Icons.chevron_right_rounded, color: AppColors.white, size: 20)],
          ),
        ),
      ),
    );
  }
}

class _PlatformTile extends StatelessWidget {
  const _PlatformTile({required this.p, required this.onTap});

  final _Platform p;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: p.color.withAlpha(0x26),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: p.color.withAlpha(0x80))),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _PlatformIcon(p: p, size: 34),
                  const SizedBox(width: 8),
                  Expanded(child: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.white))),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text('${p.total}', style: const TextStyle(fontSize: 22, height: 1, fontWeight: FontWeight.w800, color: AppColors.white)),
                  const SizedBox(width: 6),
                  Container(width: 7, height: 7, decoration: const BoxDecoration(color: Color(0xFF3DDC84), shape: BoxShape.circle)),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text('${p.online} ${AppLocalizations.of(context).homeOnline}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Color(0xFFD5DEEA))),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlatformIcon extends StatelessWidget {
  const _PlatformIcon({required this.p, this.size = 34});

  final _Platform p;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(p.color, Colors.white, 0.15)!, p.color]),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(p.icon, color: AppColors.white, size: size * EcoStyle.iconScale(p.type)),
    );
  }
}

// =====================================================================
// White stat tiles
// =====================================================================

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.devices, required this.keys, required this.uninstalled, required this.pendingEmi});

  final int devices;
  final int keys;
  final int uninstalled;
  final int pendingEmi;

  @override
  Widget build(BuildContext context) {
    final nav = Navigator.of(context);
    final l = AppLocalizations.of(context);
    final top = [
      _StatTile(icon: Icons.phone_android_rounded, label: l.homeTotalDevices, value: '$devices', onTap: () => nav.pushNamed(Routes.devices)),
      _StatTile(icon: Icons.vpn_key_rounded, iconColor: AppColors.gold, label: l.homeAvailableKeys, value: '$keys', onTap: () => nav.pushNamed(Routes.keys)),
      // Customers whose phone was released after the last EMI (lock removed).
      _StatTile(
        icon: Icons.delete_sweep_rounded,
        label: l.homeUninstallCustomers,
        value: '$uninstalled',
        onTap: () {
          customersFilterRequest.value = 'uninstalled';
          shellTab.value = ShellTabs.customers;
        },
      ),
      _StatTile(icon: Icons.currency_rupee_rounded, gold: true, label: l.homePendingEmi, value: '$pendingEmi', onTap: () => nav.pushNamed(Routes.emi)),
    ];
    final bottom = [
      _StatTile(icon: Icons.description_outlined, label: l.homeReports, onTap: () => nav.pushNamed(Routes.reports)),
      _StatTile(icon: Icons.qr_code_2_rounded, iconColor: AppColors.gold, label: l.navCustomerQr, onTap: () => shellTab.value = ShellTabs.qr),
      _StatTile(icon: Icons.play_circle_outline_rounded, label: l.homeInstallationVideo, onTap: () => nav.pushNamed(Routes.installVideos)),
      _StatTile(icon: Icons.headset_mic_rounded, label: l.navSupport, onTap: () => shellTab.value = ShellTabs.support),
    ];
    Widget row(List<Widget> tiles, double height) => SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < tiles.length; i++) ...[if (i > 0) const SizedBox(width: 8), Expanded(child: tiles[i])],
            ],
          ),
        );
    return Column(
      children: [
        row(top, 132),
        const SizedBox(height: 8),
        row(bottom, 112),
        const SizedBox(height: 10),
        _AddCustomerButton(onTap: () => nav.pushNamed(Routes.addCustomer)),
      ],
    );
  }
}

/// Gold "Add Customer" bar under the tiles; the next screen asks Android DLC / MDM / iPhone.
class _AddCustomerButton extends StatelessWidget {
  const _AddCustomerButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Ink(
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF6D57A), Color(0xFFC9962E)]),
            borderRadius: BorderRadius.circular(14),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF071735), size: 24),
              const SizedBox(width: 10),
              Text(AppLocalizations.of(context).homeAddCustomer, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF071735))),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.icon, required this.label, required this.onTap, this.value, this.iconColor = AppColors.white, this.gold = false});

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback onTap;
  final Color iconColor;

  /// Gold chip (Pending EMI).
  final bool gold;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(14), boxShadow: AppShadows.card),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(9, 10, 4, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: gold
                        ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFB98A2E), Color(0xFF7A5512)])
                        : const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.navyLight, AppColors.navy]),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, size: 21, color: gold ? AppColors.goldLight : iconColor),
                ),
                const Spacer(),
                Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, height: 1.15, fontWeight: FontWeight.w700, color: AppColors.ink)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: value == null
                          ? const SizedBox()
                          : Text(value!, maxLines: 1, style: const TextStyle(fontSize: 21, height: 1.1, fontWeight: FontWeight.w800, color: AppColors.ink)),
                    ),
                    const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.muted),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// Needs attention
// =====================================================================

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({required this.customer, required this.now});

  final Customer customer;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = customer;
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
                Text(c.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                Text(c.summary(now), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(inr(c.overdueAmount(now)), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              StatusBadge(c.device.locked ? AppLocalizations.of(context).statusLocked : AppLocalizations.of(context).statusOverdue, Tone.bad),
            ],
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Offer popup (panel → App banners, shown when the app opens)
// =====================================================================

/// Shows the offer popup once per app session, after the banners have loaded.
void _maybeShowOffer(BuildContext context) {
  if (!AppStore.live || store.offerPopupShown) return;
  final offer = store.offerBanner;
  if (offer == null) return; // banners not loaded yet, or none set
  store.offerPopupShown = true; // mark now so it fires only once this session
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (context.mounted) _showOfferPopup(context, offer);
  });
}

Future<void> _openOfferLink(String link) async {
  final uri = Uri.tryParse(link);
  if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
}

Future<void> _showOfferPopup(BuildContext context, AppBanner offer) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              children: [
                GestureDetector(
                  onTap: offer.link == null
                      ? null
                      : () {
                          Navigator.pop(ctx);
                          _openOfferLink(offer.link!);
                        },
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.6),
                    child: Image.network(
                      offer.imageUrl,
                      headers: api.authHeader,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.navy,
                        height: 180,
                        padding: const EdgeInsets.all(28),
                        alignment: Alignment.center,
                        child: Text(offer.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.navy,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(AppLocalizations.of(ctx).actionSkip, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(width: 4),
              const Icon(Icons.keyboard_double_arrow_right_rounded, size: 18),
            ]),
          ),
        ],
      ),
    ),
  );
}

// =====================================================================
// Banners (panel → App banners) and Customer QR
// =====================================================================

/// Swipeable banners under the cards. Live: images from the panel; demo: the promo cards.
class _Banners extends StatefulWidget {
  const _Banners();

  @override
  State<_Banners> createState() => _BannersState();
}

class _BannersState extends State<_Banners> {
  // Full width so the banner lines up with the cards above it.
  final controller = PageController();
  int page = 0;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _open(String? link) async {
    if (link == null) return;
    final uri = Uri.tryParse(link);
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final live = store.banners;
    final count = AppStore.live ? live.length : mockBanners.length;
    if (count == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          SizedBox(
            height: 150,
            child: PageView.builder(
              controller: controller,
              itemCount: count,
              onPageChanged: (i) => setState(() => page = i),
              itemBuilder: (context, i) => ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AppStore.live ? _imageBanner(live[i]) : _promoBanner(mockBanners[i]),
              ),
            ),
          ),
          if (count > 1) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < count; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == page ? 18 : 7,
                    height: 7,
                    decoration: BoxDecoration(color: i == page ? AppColors.gold : AppColors.line2, borderRadius: BorderRadius.circular(4)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _imageBanner(AppBanner b) {
    return Material(
      color: AppColors.navy,
      child: InkWell(
        onTap: b.link == null ? null : () => _open(b.link),
        child: Image.network(
          b.imageUrl,
          headers: api.authHeader,
          fit: BoxFit.cover,
          width: double.infinity,
          errorBuilder: (_, __, ___) => Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(16),
            child: Text(b.title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }

  Widget _promoBanner(PromoBanner b) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(gradient: LinearGradient(colors: b.colors)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(b.tag, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: AppColors.goldLight)),
          const SizedBox(height: 6),
          Text(b.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 4),
          Text(b.body, style: const TextStyle(fontSize: 13, color: Color(0xE6FFFFFF))),
        ],
      ),
    );
  }
}

/// QR the customer scans to download the Prime Locker app (panel → App versions).
Future<void> _customerQr(BuildContext context) async {
  String link;
  try {
    link = await store.customerAppLink();
  } catch (e) {
    if (context.mounted) brandSnack(context, e.toString(), error: true);
    return;
  }
  if (!context.mounted) return;
  await showAppSheet<void>(
    context,
    title: AppLocalizations.of(context).navCustomerQr,
    subtitle: AppLocalizations.of(context).qrSheetSubtitle,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: QrImageView(data: link, size: 230, backgroundColor: Colors.white)),
        const SizedBox(height: 10),
        SelectableText(link, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.copy_rounded),
          label: Text(AppLocalizations.of(ctx).actionCopyLink),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: link));
            Navigator.pop(ctx);
            brandSnack(context, AppLocalizations.of(context).toastLinkCopied);
          },
        ),
      ],
    ),
  );
}
