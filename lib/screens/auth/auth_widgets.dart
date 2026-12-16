import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/brand.dart';

/// Full-screen navy + gold auth background with corner arcs and a scrolling body.
/// Deep near-black navy used on the auth screens (darker than the in-app Brand.bg).
const _authGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF0A1A33), Color(0xFF070E1F), Color(0xFF04070F)],
  stops: [0.0, 0.5, 1.0],
);

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF04070F),
      body: Container(
        decoration: const BoxDecoration(gradient: _authGradient),
        child: Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: _CornerArcs())),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 28),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bright, glossy gold swooshes in the top-left and bottom-right corners (like the reference).
class _CornerArcs extends CustomPainter {
  const _CornerArcs();

  @override
  void paint(Canvas canvas, Size size) {
    const bright = Color(0xFFF6D57A);
    const deep = Color(0xFFBE8E2A);
    for (final top in [true, false]) {
      final center = top ? const Offset(-30, -60) : Offset(size.width + 30, size.height + 60);
      final rect = Rect.fromCircle(center: center, radius: 210);
      // Two layered ribbons per corner: a soft wide glow under a bright crisp stroke.
      for (var i = 0; i < 3; i++) {
        final r = rect.inflate(i * 22.0);
        final glow = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9 - i * 2.0
          ..strokeCap = StrokeCap.round
          ..shader = const LinearGradient(colors: [Color(0x00F6D57A), deep, bright]).createShader(r)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
        canvas.drawArc(r, top ? 0.1 : 3.25, 1.7, false, glow);

        final stroke = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2 - i * 0.7
          ..strokeCap = StrokeCap.round
          ..shader = const LinearGradient(colors: [Color(0x00F6D57A), bright]).createShader(r);
        canvas.drawArc(r, top ? 0.14 : 3.28, 1.6, false, stroke);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// App-icon logo, optional "PRIME LOCKER PRO" wordmark and tagline.
class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key, this.size = 120, this.showWordmark = true, this.tagline});

  final double size;
  final bool showWordmark;
  final String? tagline;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset('assets/images/prime-locker-pro-logo.png', width: size, height: size, fit: BoxFit.contain),
        if (showWordmark) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('PRIME LOCKER',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: 1.5, color: Colors.white)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), border: Border.all(color: Brand.gold, width: 1.4)),
                child: const Text('PRO', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1, color: Brand.gold)),
              ),
            ],
          ),
        ],
        if (tagline != null) ...[
          const SizedBox(height: 8),
          Text(tagline!, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, letterSpacing: 2.2, color: Brand.sub)),
        ],
      ],
    );
  }
}

/// Dark rounded input with a leading icon and gold focus border.
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.suffix,
    this.keyboardType,
    this.inputFormatters,
    this.autofillHints,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      autofillHints: autofillHints,
      onChanged: onChanged,
      style: const TextStyle(color: Colors.white, fontSize: 15.5),
      cursorColor: Brand.gold,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Brand.sub, fontSize: 14.5),
        prefixIcon: Icon(icon, color: Brand.gold, size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: Brand.cardDeep,
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Brand.borderSoft)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Brand.gold, width: 1.5)),
      ),
    );
  }
}

/// Small gold label with an icon, shown above a field.
class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel(this.text, this.icon, {super.key});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 2),
        child: Row(children: [
          Icon(icon, size: 16, color: Brand.gold),
          const SizedBox(width: 7),
          Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
        ]),
      );
}

/// Solid gold primary button with dark text (matches the reference login / Save MPIN buttons).
class GoldSolidButton extends StatelessWidget {
  const GoldSolidButton({super.key, required this.label, this.icon, this.onPressed, this.busy = false, this.height = 56});

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool busy;
  final double height;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    return Opacity(
      opacity: enabled || busy ? 1 : 0.5,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: enabled ? onPressed : null,
          child: Ink(
            height: height,
            decoration: BoxDecoration(
              gradient: Brand.goldGradient,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [BoxShadow(color: Color(0x55E6B94C), blurRadius: 16, offset: Offset(0, 4))],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (busy)
                  const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4, color: Color(0xFF071735)))
                else if (icon != null)
                  Icon(icon, color: const Color(0xFF071735), size: 22),
                if (busy || icon != null) const SizedBox(width: 10),
                Text(busy ? AppLocalizations.of(context).authPleaseWait : label,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF071735))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Outlined (ghost) button on the dark background.
class GhostButton extends StatelessWidget {
  const GhostButton({super.key, required this.label, this.icon, required this.onPressed});

  final String label;
  final IconData? icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onPressed,
        child: Container(
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Brand.borderSoft, width: 1.3),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 19, color: Brand.gold), const SizedBox(width: 9)],
              Text(label, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small outlined pill button (e.g. "Forgot MPIN?").
class GhostPill extends StatelessWidget {
  const GhostPill({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Brand.borderSoft, width: 1.2),
          ),
          child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
        ),
      ),
    );
  }
}

/// Red error banner for the dark auth screens.
class AuthError extends StatelessWidget {
  const AuthError(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0x22FF5A5F),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0x55FF5A5F)),
        ),
        child: Row(children: [
          const Icon(Icons.error_outline_rounded, color: Brand.red, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13.5, color: Colors.white))),
        ]),
      );
}

/// A row of gold-bordered boxes for a 4-digit MPIN, with a built-in show/hide eye.
/// A single transparent TextField behind the boxes captures the input.
class PinBoxes extends StatefulWidget {
  const PinBoxes({
    super.key,
    required this.controller,
    this.length = 4,
    this.autofocus = false,
    this.onChanged,
    this.onCompleted,
  });

  final TextEditingController controller;
  final int length;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<PinBoxes> createState() => _PinBoxesState();
}

class _PinBoxesState extends State<PinBoxes> {
  final _focus = FocusNode();
  bool _obscure = true;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF07101F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Brand.gold, width: 1.4),
        boxShadow: const [BoxShadow(color: Color(0x2EE6B94C), blurRadius: 18)],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Bright gold reflection glowing along the top edge (matches the reference).
          Positioned(
            top: -6,
            left: 18,
            right: 18,
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                gradient: const LinearGradient(colors: [Color(0x00F6D57A), Color(0xFFF6D57A), Color(0x00F6D57A)]),
                boxShadow: const [BoxShadow(color: Color(0x66F6D57A), blurRadius: 10)],
              ),
            ),
          ),
          _row(text),
        ],
      ),
    );
  }

  Widget _row(String text) {
    return Stack(
        children: [
          // Transparent field (bottom of the stack) captures taps on the boxes + keystrokes.
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                autofocus: widget.autofocus,
                keyboardType: TextInputType.number,
                showCursor: false,
                enableInteractiveSelection: false,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(widget.length)],
                onChanged: (v) {
                  setState(() {});
                  widget.onChanged?.call(v);
                  if (v.length == widget.length) widget.onCompleted?.call(v);
                },
              ),
            ),
          ),
          // Visible boxes on top but pointer-transparent (taps fall through to the field);
          // only the eye button stays interactive. Each box is a square that fills a quarter of
          // the width, so they stay large; the eye is pinned to the right.
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.length; i++) ...[
                Expanded(
                  child: IgnorePointer(
                    child: AspectRatio(aspectRatio: 1, child: _box(i < text.length ? text[i] : null)),
                  ),
                ),
                if (i != widget.length - 1) const SizedBox(width: 12),
              ],
              const SizedBox(width: 10),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: Brand.gold, size: 24),
              ),
            ],
          ),
        ],
      );
  }

  Widget _box(String? ch) {
    final filled = ch != null;
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF0A1628),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: filled ? Brand.gold : Brand.borderSoft, width: 1.4),
      ),
      child: filled
          ? (_obscure
              ? Container(width: 12, height: 12, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle))
              : Text(ch, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white)))
          : const SizedBox.shrink(),
    );
  }
}
