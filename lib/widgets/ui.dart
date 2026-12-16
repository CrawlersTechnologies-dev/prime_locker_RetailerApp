import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/theme.dart';
import '../data/models.dart';

// =====================================================================
// Buttons
// =====================================================================

/// Navy gradient button (52 px), the main action on every screen.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, this.onPressed, this.icon, this.busy = false, this.danger = false, this.height = 52});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;
  final bool danger;
  final double height;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    return Opacity(
      opacity: enabled || busy ? 1.0 : 0.5,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: danger ? null : AppGradients.navy,
          color: danger ? AppColors.lockRed : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: enabled ? onPressed : null,
            child: Center(
              child: busy
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.white))
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[Icon(icon, color: AppColors.white, size: 20), const SizedBox(width: 8)],
                        Flexible(
                          child: Text(label,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.white, fontSize: 16, fontWeight: FontWeight.w600)),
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

/// White outlined button.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, this.onPressed, this.icon, this.height = 48, this.color});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? AppColors.ink;
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1.0,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.line2)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: SizedBox(
            height: height,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: 8)],
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: fg))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small navy pill button used inside cards ("Collect").
class SmallButton extends StatelessWidget {
  const SmallButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      decoration: BoxDecoration(gradient: AppGradients.navy, borderRadius: BorderRadius.circular(10)),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(child: Text(label, style: const TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w600))),
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// Layout
// =====================================================================

/// Gold rings in the top-right corner of most screens.
class RingsPainter extends CustomPainter {
  const RingsPainter({this.center = const Offset(368, -6), this.faint = false});

  final Offset center;

  /// Softer rings for dark headers.
  final bool faint;

  @override
  void paint(Canvas canvas, Size size) {
    const radii = [44.0, 74.0, 104.0, 134.0, 164.0];
    const alphas = [0.3, 0.2, 0.13, 0.08, 0.05];
    final scale = faint ? 1.0 : size.width / 390;
    final dx = faint ? size.width - (390 - center.dx) : center.dx * scale;
    for (var i = 0; i < radii.length; i++) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.gold.withAlpha((alphas[i] * (faint ? 0.6 : 1) * 255).round());
      canvas.drawCircle(Offset(dx, center.dy), radii[i], paint);
    }
  }

  @override
  bool shouldRepaint(covariant RingsPainter oldDelegate) => false;
}

/// Standard screen: dark navy header, scrolling body on the cream background, optional fixed bottom bar.
class AppScreen extends StatelessWidget {
  const AppScreen({super.key, required this.title, required this.body, this.trailing, this.bottom, this.onBack, this.showBack = true, this.below, this.subtitle});

  final String title;
  final String? subtitle;
  final Widget body;
  final Widget? trailing;
  final Widget? bottom;
  final VoidCallback? onBack;
  final bool showBack;

  /// Shown under the header and above the body (e.g. step progress).
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            TopBar(title: title, subtitle: subtitle, trailing: trailing, onBack: onBack, showBack: showBack),
            if (below != null) Padding(padding: const EdgeInsets.only(top: 12), child: below!),
            Expanded(child: body),
            if (bottom != null) BottomBar(child: bottom!),
          ],
        ),
      ),
    );
  }
}

/// Screen header. Dark (default): navy block with rounded bottom corners that also covers the
/// status bar, white round back button, white title, gold rings (client reference theme).
/// Light: plain back arrow + title, for sign-in screens.
class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.title, this.trailing, this.onBack, this.showBack = true, this.dark = true, this.subtitle, this.leadingIcon});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onBack;
  final bool showBack;
  final bool dark;

  /// Small icon before the title on tab screens (e.g. Customers).
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    if (!dark) {
      return SizedBox(
        height: 56,
        child: Padding(
          padding: EdgeInsets.only(left: showBack ? 4 : 20, right: 8),
          child: Row(
            children: [
              if (showBack)
                IconButton(
                  tooltip: 'Back',
                  onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
                ),
              Expanded(
                child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      );
    }
    final top = MediaQuery.of(context).padding.top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0D294A), AppColors.navy]),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
        ),
        child: Stack(
          children: [
            const Positioned(right: 0, top: 0, width: 220, height: 160, child: IgnorePointer(child: CustomPaint(painter: RingsPainter(center: Offset(390, -10), faint: true)))),
            Padding(
              padding: EdgeInsets.fromLTRB(showBack ? 14 : 20, top + 12, 14, 18),
              child: Row(
                children: [
                  if (showBack) ...[
                    Semantics(
                      button: true,
                      label: 'Back',
                      child: Material(
                        color: AppColors.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onBack ?? () => Navigator.of(context).maybePop(),
                          child: const SizedBox(width: 40, height: 40, child: Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.navy)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  if (leadingIcon != null) ...[
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(color: const Color(0x1FFFFFFF), borderRadius: BorderRadius.circular(11)),
                      child: Icon(leadingIcon, size: 20, color: AppColors.white),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.white)),
                        if (subtitle != null)
                          Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: Color(0xFFA9B3C4))),
                      ],
                    ),
                  ),
                  if (trailing != null)
                    TextButtonTheme(
                      data: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: AppColors.goldLight)),
                      child: IconTheme(
                        data: const IconThemeData(color: AppColors.white),
                        child: DefaultTextStyle.merge(style: const TextStyle(color: AppColors.white), child: trailing!),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// White pill button for the dark header ("+ Enrol", "Customer App").
class HeaderPill extends StatelessWidget {
  const HeaderPill({super.key, required this.label, required this.onTap, this.icon, this.gold = false});

  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  /// Gold outline on navy instead of solid white (e.g. "QR Portal").
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final fg = gold ? AppColors.goldLight : AppColors.navy;
    return Material(
      color: gold ? const Color(0x22D4A537) : AppColors.white,
      shape: StadiumBorder(side: gold ? const BorderSide(color: Color(0x99D4A537)) : BorderSide.none),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 16, color: fg), const SizedBox(width: 6)],
              Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}

/// White tile with a navy icon chip and a beige corner shape (Home quick actions, reference theme).
class ActionTile extends StatelessWidget {
  const ActionTile({super.key, required this.label, required this.icon, required this.onTap, this.alert = false, this.caption, this.value});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  /// Red chip instead of navy (e.g. overdue).
  final bool alert;
  final String? caption;

  /// Shown instead of the icon chip, e.g. a count ("40").
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(18), boxShadow: AppShadows.card),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned(
                right: -22,
                top: -22,
                child: Container(width: 64, height: 64, decoration: BoxDecoration(color: AppColors.beige.withAlpha(0xB3), shape: BoxShape.circle)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 10, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: alert ? AppColors.lockRed : AppColors.navy,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: (alert ? AppColors.lockRed : AppColors.navy).withAlpha(0x40), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: value != null
                          ? Text(value!, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.white))
                          : Icon(icon, size: 21, color: AppColors.white),
                    ),
                    const Spacer(),
                    Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.2)),
                    if (caption != null) Text(caption!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fixed area at the bottom of a screen for the main button.
class BottomBar extends StatelessWidget {
  const BottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: AppColors.white, border: Border(top: BorderSide(color: AppColors.divider))),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
      child: child,
    );
  }
}

/// Step progress under the top bar ("Step 1 of 3").
class StepBar extends StatelessWidget {
  const StepBar({super.key, required this.step, this.total = 3});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
      child: Row(
        children: List.generate(total, (i) {
          return Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: i == total - 1 ? 0 : 6),
              decoration: BoxDecoration(
                gradient: i < step ? AppGradients.navy : null,
                color: i < step ? null : AppColors.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class StepLabel extends StatelessWidget {
  const StepLabel(this.step, {super.key, this.total = 3});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Text('Step $step of $total', style: const TextStyle(fontSize: 13, color: Color(0xFFC9D1DE))),
      );
}

/// White card with a light border and soft shadow.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap, this.radius = 18, this.color = AppColors.white});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: AppShadows.card,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Grey uppercase heading above a group ("CONTROLS").
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(text.toUpperCase(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted, letterSpacing: 0.4))),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Bold section heading with an optional link ("Needs attention · See all 9").
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(width: 4, height: 18, decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 10),
        Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(foregroundColor: AppColors.blue, padding: const EdgeInsets.symmetric(horizontal: 4), minimumSize: const Size(0, 32)),
            child: Text(action!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          ),
      ],
    );
  }
}

// =====================================================================
// Small pieces
// =====================================================================

({Color bg, Color fg}) toneColors(Tone tone) => switch (tone) {
      Tone.ok => (bg: AppColors.okBg, fg: AppColors.ok),
      Tone.bad => (bg: AppColors.badBg, fg: AppColors.bad),
      Tone.warn => (bg: AppColors.warnBg, fg: AppColors.warn),
      Tone.mute => (bg: AppColors.muteBg, fg: AppColors.muted),
      Tone.info => (bg: AppColors.blueTint, fg: AppColors.blue),
    };

/// Status pill with a dot ("● Locked").
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.label, this.tone, {super.key});

  final String label;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final c = toneColors(tone);
    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: c.fg, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: c.fg)),
        ],
      ),
    );
  }
}

/// Round initials avatar.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({super.key, required this.initials, this.index = 0, this.size = 40});

  final String initials;
  final int index;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = SoftTone.avatars[index % SoftTone.avatars.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: t.bg, shape: BoxShape.circle),
      child: Text(initials, style: TextStyle(fontSize: size * 0.35, fontWeight: FontWeight.w600, color: t.fg)),
    );
  }
}

/// 34 px tinted icon chip.
class SoftIcon extends StatelessWidget {
  const SoftIcon(this.icon, this.tone, {super.key, this.size = 34});

  final IconData icon;
  final SoftTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    // Client design: navy icon squares everywhere; red for danger, gold icon for keys/money.
    final danger = identical(tone, SoftTone.red);
    final goldIcon = identical(tone, SoftTone.gold);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: danger ? const [Color(0xFFFF6B6B), AppColors.lockRed] : const [AppColors.navyLight, AppColors.navy],
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, size: size * 0.55, color: goldIcon ? AppColors.gold : AppColors.white),
    );
  }
}

/// Gradient icon tile (Home shortcuts, login options).
class GradientIcon extends StatelessWidget {
  const GradientIcon(this.icon, this.tone, {super.key, this.size = 42});

  final IconData icon;
  final TileTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(gradient: tone.gradient, borderRadius: BorderRadius.circular(size * 0.31), boxShadow: tone.shadow),
      child: Icon(icon, color: AppColors.white, size: size * 0.5),
    );
  }
}

/// iOS-style toggle from the designs (44 × 26). Red when [danger] and on.
class AppToggle extends StatelessWidget {
  const AppToggle({super.key, required this.value, required this.onChanged, this.danger = false, this.label});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool danger;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: label,
      button: true,
      child: GestureDetector(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 44,
          height: 26,
          decoration: BoxDecoration(
            color: value ? (danger ? AppColors.lockRed : null) : const Color(0xFFCBD3DF),
            gradient: value && !danger ? AppGradients.navy : null,
            borderRadius: BorderRadius.circular(13),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 160),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 2, offset: Offset(0, 1))],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Segmented control on a light grey track (Android / iPhone / Smart TV).
class Segmented<T> extends StatelessWidget {
  const Segmented({super.key, required this.options, required this.value, required this.onChanged, this.labelOf});

  final List<T> options;
  final T value;
  final ValueChanged<T> onChanged;
  final String Function(T)? labelOf;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.line)),
      child: Row(
        children: options.map((o) {
          final selected = o == value;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(o),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? AppColors.navy : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  labelOf?.call(o) ?? '$o',
                  style: TextStyle(fontSize: 14, fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: selected ? AppColors.gold : AppColors.muted),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Filter pills above lists ("All 214", "Overdue 9").
class FilterPills<T> extends StatelessWidget {
  const FilterPills({super.key, required this.options, required this.value, required this.onChanged});

  /// value → label
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: options.entries.map((e) {
          final selected = e.key == value;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onChanged(e.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: selected ? const LinearGradient(colors: [AppColors.navyLight, AppColors.navy]) : null,
                  color: selected ? null : AppColors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: selected ? null : Border.all(color: AppColors.line2),
                  boxShadow: selected ? AppShadows.card : null,
                ),
                child: Text(e.value, style: TextStyle(fontSize: 13, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: selected ? AppColors.gold : AppColors.ink2)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Selectable option card with a check (replaces radio buttons).
class OptionCard extends StatelessWidget {
  const OptionCard({super.key, required this.title, this.subtitle, required this.selected, required this.onTap});

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.tabTint : AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? AppColors.navy : AppColors.line2, width: selected ? 2 : 1),
        ),
        child: Row(
          children: [
            Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, color: selected ? AppColors.navy : AppColors.faint, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  if (subtitle != null) Text(subtitle!, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Coloured info strip ("Model supported", warnings).
class NoteBox extends StatelessWidget {
  const NoteBox({super.key, required this.tone, this.title, required this.text, this.icon});

  final Tone tone;
  final String? title;
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = toneColors(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[Icon(icon, size: 20, color: c.fg), const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) Text(title!, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.fg)),
                Text(text, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.ink2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A row in a settings-style list.
class ListRow extends StatelessWidget {
  const ListRow({super.key, required this.title, this.leading, this.trailing, this.subtitle, this.onTap, this.showChevron = false, this.titleColor});

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: titleColor ?? AppColors.ink)),
                  if (subtitle != null) Text(subtitle!, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
            if (showChevron) const Icon(Icons.chevron_right_rounded, color: AppColors.faint),
          ],
        ),
      ),
    );
  }
}

/// Card containing rows separated by thin lines.
class GroupCard extends StatelessWidget {
  const GroupCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) items.add(const Divider(height: 1, thickness: 1, color: AppColors.divider));
      items.add(children[i]);
    }
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.card,
      ),
      child: Material(type: MaterialType.transparency, child: Column(children: items)),
    );
  }
}

/// Label/value row used on receipts and summaries.
class KeyValueRow extends StatelessWidget {
  const KeyValueRow(this.label, this.value, {super.key, this.bold = false, this.valueColor, this.last = false, this.mono = false});

  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;
  final bool last;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: AppColors.divider))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: (mono ? kMono : const TextStyle()).copyWith(fontSize: 14, fontWeight: bold ? FontWeight.w600 : FontWeight.w500, color: valueColor ?? AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// Empty list message.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.message, this.action});

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SoftIcon(icon, SoftTone.blue, size: 52),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13.5, height: 1.45, color: AppColors.muted)),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

/// Floating message at the bottom.
void showToast(BuildContext context, String message, {bool error = false}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    content: Row(
      children: [
        Icon(error ? Icons.error_outline_rounded : Icons.check_circle_rounded, color: error ? const Color(0xFFFF9C9C) : const Color(0xFF7FE0B5), size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(message)),
      ],
    ),
  ));
}

// =====================================================================
// Dark navy cards (client Home design): summary cards on every main screen
// =====================================================================

BoxDecoration darkCardDecoration({double radius = 18}) => BoxDecoration(
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.navyLight, AppColors.navy]),
      borderRadius: BorderRadius.circular(radius),
      boxShadow: const [BoxShadow(color: Color(0x3307182E), blurRadius: 18, offset: Offset(0, 8))],
    );

/// Dark navy card with a gold-icon title row and any content below.
class DarkCard extends StatelessWidget {
  const DarkCard({super.key, required this.icon, required this.title, this.subtitle, this.trailing, this.child});

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: darkCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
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
                      child: Text(title, maxLines: 1, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.white)),
                    ),
                    if (subtitle != null) Text(subtitle!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: Color(0xFFB9C6DA))),
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
          if (child != null) ...[const SizedBox(height: 14), child!],
        ],
      ),
    );
  }
}

/// Outlined translucent button for dark cards ("View All ›", "Total 65 ›").
class GlassButton extends StatelessWidget {
  const GlassButton({super.key, required this.child, required this.onTap});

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

/// Glass stat cell inside a dark card: dot + label, big value. Optional tap / selected (used as a filter).
class DarkStat extends StatelessWidget {
  const DarkStat({super.key, required this.label, required this.value, this.color = AppColors.gold, this.onTap, this.selected = false, this.icon});

  final String label;
  final String value;

  /// Accent: dot / icon chip colour and the selected border.
  final Color color;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color.withAlpha(0x2E) : const Color(0x0DFFFFFF),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? color : const Color(0x2EFFFFFF), width: selected ? 1.5 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (icon != null)
                    ColorChip(icon!, color, size: 28)
                  else
                    Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  SizedBox(width: icon != null ? 7 : 6),
                  Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Color(0xFFD5DEEA)))),
                ],
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(value, maxLines: 1, style: const TextStyle(fontSize: 21, height: 1.1, fontWeight: FontWeight.w800, color: AppColors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Row of [DarkStat]s with equal widths.
class DarkStatRow extends StatelessWidget {
  const DarkStatRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(width: 8), Expanded(child: children[i])],
        ],
      ),
    );
  }
}

/// Coloured gradient icon square (Android green, iOS blue, TV purple…).
class ColorChip extends StatelessWidget {
  const ColorChip(this.icon, this.color, {super.key, this.size = 34});

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(color, Colors.white, 0.15)!, color]),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, color: AppColors.white, size: size * 0.6),
    );
  }
}

/// Platform colours and icons from the client Home design.
class PlatformStyle {
  static const android = Color(0xFF2BB673);
  static const ios = Color(0xFF168BFF);
  static const tv = Color(0xFF7B5CFF);

  static Color color(DeviceType t) => switch (t) {
        DeviceType.android => android,
        DeviceType.iphone => ios,
        DeviceType.tv => tv,
      };

  static IconData icon(DeviceType t) => switch (t) {
        DeviceType.android => Icons.android_rounded,
        DeviceType.iphone => Icons.apple_rounded,
        DeviceType.tv => Icons.connected_tv_rounded,
      };

  static String name(DeviceType t) => switch (t) {
        DeviceType.android => 'Android',
        DeviceType.iphone => 'iOS',
        DeviceType.tv => 'Smart TV',
      };
}
