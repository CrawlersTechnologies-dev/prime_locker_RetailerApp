import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../core/format.dart';
import '../data/api_client.dart';
import '../data/app_store.dart';
import '../screens/shell.dart';

/// Navy + gold look from the client's reference screens (Add Customer, Customer list, Customer details).
class Brand {
  static const bg = Color(0xFF061430);
  static const bg2 = Color(0xFF0A1D40);
  static const card = Color(0xFF0B2148);
  static const cardDeep = Color(0xFF081A3A);
  static const border = Color(0xFFC9A24A);
  static const borderSoft = Color(0x66C9A24A);
  static const gold = Color(0xFFE6B94C);
  static const goldDeep = Color(0xFFC79A2E);
  static const text = Colors.white;
  static const sub = Color(0xFFB7C3D8);
  static const line = Color(0x33C9A24A);
  static const green = Color(0xFF20C77A);
  static const red = Color(0xFFFF5A5F);
  static const amber = Color(0xFFF2B33D);

  static const pageGradient = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0B2350), bg]);
  static const cardGradient = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0E2A57), cardDeep]);
  static const goldGradient = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF6D57A), goldDeep]);
}

/// Screen frame: brand header (☰ · logo · bell · profile), page title with gold underline,
/// body on the navy page, and the bottom tab bar (Home · Customers · Devices · Support · Account).
class BrandScaffold extends StatelessWidget {
  const BrandScaffold({
    super.key,
    required this.title,
    required this.body,
    this.trailing,
    this.showBack = true,
    this.tab = ShellTabs.customers,
    this.inShell = false,
  });

  final String title;
  final Widget body;
  final Widget? trailing;
  final bool showBack;

  /// Highlighted tab in the bottom bar.
  final int tab;

  /// true when the screen is itself a tab of the Shell (no own bottom bar or drawer).
  final bool inShell;

  @override
  Widget build(BuildContext context) {
    final content = AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: Brand.pageGradient),
        child: Column(
          children: [
            const BrandHeader(),
            _PageTitle(title: title, showBack: showBack, trailing: trailing),
            Expanded(child: body),
          ],
        ),
      ),
    );
    if (inShell) return content;
    return Scaffold(
      backgroundColor: Brand.bg,
      drawer: const AppDrawer(),
      body: content,
      bottomNavigationBar: BrandTabBar(current: tab),
    );
  }
}

/// ☰ · shield logo + PRIME LOCKER (PRO) · bell · profile.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0E2A57), Color(0xFF071735)]),
        border: Border(bottom: BorderSide(color: Brand.border, width: 1.2)),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
      ),
      padding: EdgeInsets.fromLTRB(4, top + 4, 10, 12),
      child: Row(
        children: [
          Builder(
            builder: (ctx) => IconButton(
              tooltip: 'Menu',
              onPressed: () => Scaffold.maybeOf(ctx)?.openDrawer(),
              icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 30),
            ),
          ),
          const Expanded(child: BrandLogo()),
          ListenableBuilder(
            listenable: store,
            builder: (context, _) => _RoundIcon(
              icon: Icons.notifications_none_rounded,
              label: 'Notifications',
              dot: store.hasUnread,
              onTap: () => Navigator.of(context).pushNamed(Routes.notifications),
            ),
          ),
        ],
      ),
    );
  }
}

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key});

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
            Image.asset('assets/images/prime-locker-pro-mark.png', width: 46, height: 46, fit: BoxFit.contain),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('PRIME LOCKER', style: TextStyle(fontSize: 21, height: 1.0, fontWeight: FontWeight.w800, letterSpacing: 0.8, color: Brand.gold)),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), border: Border.all(color: Brand.gold, width: 1.4)),
                      child: const Text('PRO', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Brand.gold)),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                const Text('SECURE  •  MANAGE  •  CONTROL', style: TextStyle(fontSize: 8.5, letterSpacing: 1.6, fontWeight: FontWeight.w500, color: Color(0xE6FFFFFF))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, required this.label, required this.onTap, this.dot = false, this.outlined = false});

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
          width: 46,
          height: 46,
          decoration: BoxDecoration(shape: BoxShape.circle, border: outlined ? Border.all(color: Brand.gold, width: 2) : null),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, color: outlined ? Brand.gold : Brand.gold, size: outlined ? 26 : 28),
              if (dot)
                Positioned(top: 8, right: 10, child: Container(width: 9, height: 9, decoration: const BoxDecoration(color: Color(0xFFFF3B3B), shape: BoxShape.circle))),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageTitle extends StatelessWidget {
  const _PageTitle({required this.title, required this.showBack, this.trailing});

  final String title;
  final bool showBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(showBack ? 6 : 20, 10, 14, 10),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              tooltip: 'Back',
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
            ),
          if (showBack) const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 6),
                Container(width: 120, height: 3.5, decoration: BoxDecoration(gradient: Brand.goldGradient, borderRadius: BorderRadius.circular(2))),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Bottom bar for pushed screens: tapping a tab goes back to the Shell on that tab.
class BrandTabBar extends StatelessWidget {
  const BrandTabBar({super.key, required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    Widget item(IconData icon, String label, int index) {
      // Highlight the tab the user is actually on (e.g. a screen pushed from Account keeps
      // Account lit), not a static default — fixes the nav wrongly showing "Customers".
      final active = index == shellTab.value;
      final color = active ? Brand.gold : const Color(0xFFDCE3EE);
      return Expanded(
        child: InkWell(
          onTap: () {
            shellTab.value = index;
            Navigator.of(context).popUntil((r) => r.settings.name == Routes.home || r.isFirst);
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 26, color: color),
              const SizedBox(height: 3),
              Text(label, style: TextStyle(fontSize: 12.5, fontWeight: active ? FontWeight.w700 : FontWeight.w500, color: color)),
              const SizedBox(height: 4),
              Container(width: active ? 34 : 0, height: 3, decoration: BoxDecoration(color: Brand.gold, borderRadius: BorderRadius.circular(2))),
            ],
          ),
        ),
      );
    }

    return Container(
      height: 70 + bottom,
      padding: EdgeInsets.only(bottom: bottom),
      decoration: const BoxDecoration(
        color: Color(0xFF071735),
        border: Border(top: BorderSide(color: Brand.borderSoft)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Row(
        children: [
          item(Icons.home_outlined, 'Home', ShellTabs.home),
          item(Icons.people_alt_outlined, 'Customers', ShellTabs.customers),
          item(Icons.qr_code_2_outlined, 'Customer QR', ShellTabs.qr),
          item(Icons.headset_mic_outlined, 'Support', ShellTabs.support),
          item(Icons.person_outline_rounded, 'Account', ShellTabs.more),
        ],
      ),
    );
  }
}

/// Dark square with a gold icon (left of each Add Customer field).
class GoldIconBox extends StatelessWidget {
  const GoldIconBox(this.icon, {super.key, this.size = 56});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF16233A), Color(0xFF050B16)]),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3))],
      ),
      child: Icon(icon, color: Brand.gold, size: size * 0.48),
    );
  }
}

/// Small gold-outlined icon used in info rows.
class GoldOutlineIcon extends StatelessWidget {
  const GoldOutlineIcon(this.icon, {super.key, this.size = 40});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Brand.border, width: 1.3), color: const Color(0x14C9A24A)),
      child: Icon(icon, color: Brand.gold, size: size * 0.52),
    );
  }
}

/// Navy card with a thin gold border.
class GoldCard extends StatelessWidget {
  const GoldCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.radius = 18});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: Brand.cardGradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Brand.borderSoft, width: 1.2),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 16, offset: Offset(0, 8))],
      ),
      child: child,
    );
  }
}

/// Navy button with gold border and gold text ("Save Customer", "Scan IMEI 1").
class GoldButton extends StatelessWidget {
  const GoldButton({super.key, required this.label, this.icon, this.onPressed, this.busy = false, this.height = 60, this.fontSize = 19});

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool busy;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Opacity(
        opacity: enabled || busy ? 1 : 0.55,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: enabled ? onPressed : null,
            child: Ink(
              height: height,
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF13305E), Color(0xFF071735)]),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Brand.gold, width: 1.6),
                boxShadow: const [BoxShadow(color: Color(0x4D000000), blurRadius: 10, offset: Offset(0, 4))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (busy)
                    const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4, color: Brand.gold))
                  else if (icon != null)
                    Icon(icon, color: Brand.gold, size: fontSize + 5),
                  if (busy || icon != null) const SizedBox(width: 10),
                  Flexible(
                    child: Text(busy ? 'Please wait…' : label,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600, color: Brand.gold)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Coloured status pill: ● Active / ● Locked.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.color, this.onTap, this.chevron = false});

  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(color: color.withAlpha(0x26), borderRadius: BorderRadius.circular(999), border: Border.all(color: color.withAlpha(0xB3), width: 1.2)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 9, height: 9, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 7),
            Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color == Brand.green ? const Color(0xFF8CF0BE) : color)),
            if (chevron) ...[const SizedBox(width: 4), Icon(Icons.chevron_right_rounded, size: 18, color: color)],
          ],
        ),
      ),
    );
  }
}

/// Customer photo with gold frame; falls back to initials. Protected media needs the token.
class CustomerPhoto extends StatelessWidget {
  const CustomerPhoto({super.key, required this.url, required this.name, this.width = 150, this.height = 210});

  final String? url;
  final String name;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: const Color(0xFF13305E),
      alignment: Alignment.center,
      child: Text(initialsOf(name), style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700, color: Brand.gold)),
    );
    final src = api.mediaUrl(url);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: Brand.gold, width: 1.6)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.5),
        child: src == null
            ? fallback
            : Image.network(src, headers: api.authHeader, fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback,
                loadingBuilder: (_, child, p) => p == null ? child : Container(color: const Color(0xFF13305E))),
      ),
    );
  }
}

/// One line of the customer card: gold icon · label · value.
class InfoLine extends StatelessWidget {
  const InfoLine({super.key, required this.icon, required this.label, required this.value, this.last = false, this.mono = false});

  final IconData icon;
  final String label;
  final String value;
  final bool last;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: Brand.line))),
      child: Row(
        children: [
          GoldOutlineIcon(icon, size: 34),
          const SizedBox(width: 10),
          // Label keeps its own width; the value takes the rest and shrinks to fit rather than
          // cutting off (a 15-digit IMEI or a date always shows in full).
          Text(label, maxLines: 1, style: const TextStyle(fontSize: 13.5, color: Brand.sub)),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(value, maxLines: 1,
                    textDirection: isNumericText(value) ? TextDirection.ltr : null,
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: Colors.white, fontFeatures: mono ? const [FontFeature.tabularFigures()] : null)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "2026-07-26 19:40:34" as on the reference screens.
String stamp(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
}

void brandSnack(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), backgroundColor: error ? AppColors.bad : AppColors.ink));
}
