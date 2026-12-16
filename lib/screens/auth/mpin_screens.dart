import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/errors.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/brand.dart';
import '../../widgets/fields.dart';
import '../../widgets/ui.dart';
import 'auth_widgets.dart';

/// Small logo + rings header reused by the auth screens.
class AuthLogoHeader extends StatelessWidget {
  const AuthLogoHeader({super.key, this.height = 200, this.logoSize = 110, this.showBack = false});

  final double height;
  final double logoSize;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: RingsPainter(center: Offset(380, -10)))),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Image.asset('assets/images/prime-locker-pro-logo.png', width: logoSize, height: logoSize, fit: BoxFit.contain),
            ),
          ),
          if (showBack)
            Positioned(
              left: 4,
              top: 4,
              child: SafeArea(
                child: IconButton(
                  tooltip: AppLocalizations.of(context).authBack,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// =====================================================================
// MPIN quick login (return visits)
// =====================================================================

class MpinLoginScreen extends StatefulWidget {
  const MpinLoginScreen({super.key, required this.mobile});

  final String mobile;

  @override
  State<MpinLoginScreen> createState() => _MpinLoginScreenState();
}

class _MpinLoginScreenState extends State<MpinLoginScreen> {
  final pin = TextEditingController();
  bool busy = false;
  String? error;

  @override
  void dispose() {
    pin.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await store.mpinLogin(widget.mobile, pin.text);
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false);
    } on AppError catch (e) {
      setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _differentAccount() async {
    await store.forgetLoginHint();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(Routes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 10),
          const AuthLogo(size: 118, showWordmark: false),
          const SizedBox(height: 18),
          _GoldRuleTitle(l.authWelcomeWhite, l.authWelcomeGold),
          const SizedBox(height: 10),
          Text(widget.mobile.trim().isEmpty ? l.authEnterMpin : l.authEnterMpinFor.replaceAll('%m%', formatMobile(widget.mobile)),
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 14.5, color: Brand.sub)),
          const SizedBox(height: 26),
          if (error != null) AuthError(error!),
          AuthFieldLabel(l.authMpinLabel, Icons.lock_outline_rounded),
          PinBoxes(
            controller: pin,
            autofocus: true,
            onChanged: (_) => setState(() => error = null),
            onCompleted: (_) => _login(),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: GhostPill(
              label: l.authForgotMpin,
              onTap: () => Navigator.of(context).pushNamed(Routes.forgotMpin, arguments: widget.mobile),
            ),
          ),
          const SizedBox(height: 18),
          GoldSolidButton(label: l.authLogin, icon: Icons.lock_rounded, busy: busy, onPressed: pin.text.length >= 4 ? _login : null),
          const SizedBox(height: 20),
          _dividerText(l.authUsePassword, () => Navigator.of(context).pushNamed(Routes.loginUsername)),
          const SizedBox(height: 14),
          Center(
            child: TextButton.icon(
              onPressed: _differentAccount,
              icon: const Icon(Icons.person_outline_rounded, size: 18, color: Brand.sub),
              label: Text(l.authSignInElse, style: const TextStyle(fontSize: 13.5, color: Brand.sub)),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// MPIN setup (after first password login, or from Account)
// =====================================================================

class MpinSetupScreen extends StatefulWidget {
  const MpinSetupScreen({super.key, this.firstTime = false});

  /// true when shown right after the first password login (offers "Skip for now").
  final bool firstTime;

  @override
  State<MpinSetupScreen> createState() => _MpinSetupScreenState();
}

class _MpinSetupScreenState extends State<MpinSetupScreen> {
  final pin = TextEditingController();
  final confirm = TextEditingController();
  bool busy = false;
  String? error;

  @override
  void dispose() {
    pin.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await store.setupMpin(pin.text, confirm.text);
      if (!mounted) return;
      showToast(context, AppLocalizations.of(context).authMpinSaved);
      _done();
    } on AppError catch (e) {
      setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _done() {
    if (widget.firstTime) {
      Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!widget.firstTime)
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              ),
            ),
          const SizedBox(height: 6),
          const AuthLogo(size: 116, showWordmark: false),
          const SizedBox(height: 18),
          _GoldRuleTitle(l.authSetQuickPrefix, l.authMpinLabel),
          const SizedBox(height: 10),
          Text(l.authMpinIntro,
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Brand.sub)),
          const SizedBox(height: 26),
          if (error != null) AuthError(error!),
          AuthFieldLabel(l.authNewMpin, Icons.lock_outline_rounded),
          PinBoxes(controller: pin, onChanged: (_) => setState(() => error = null)),
          const SizedBox(height: 16),
          AuthFieldLabel(l.authConfirmMpin, Icons.lock_outline_rounded),
          PinBoxes(controller: confirm, onChanged: (_) => setState(() => error = null)),
          const SizedBox(height: 22),
          GoldSolidButton(label: l.authSaveMpin, icon: Icons.lock_rounded, busy: busy, onPressed: _save),
          if (widget.firstTime) ...[
            const SizedBox(height: 16),
            _dividerText(l.authSkipNow, busy ? () {} : _done),
          ],
        ],
      ),
    );
  }
}

/// Centered title with a gold rule either side; the second word is gold.
class _GoldRuleTitle extends StatelessWidget {
  const _GoldRuleTitle(this.white, this.gold);

  final String white;
  final String gold;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: _GoldRule()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: RichText(
            text: TextSpan(children: [
              TextSpan(text: white, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
              TextSpan(text: gold, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Brand.gold)),
            ]),
          ),
        ),
        const Expanded(child: _GoldRule()),
      ],
    );
  }
}

class _GoldRule extends StatelessWidget {
  const _GoldRule();
  @override
  Widget build(BuildContext context) => Container(
        height: 2,
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0x00E6B94C), Brand.gold]),
        ),
      );
}

/// A centered tappable label with a gold rule on each side ("Use Password Instead", "Skip for now").
Widget _dividerText(String label, VoidCallback onTap) => Row(
      children: [
        const Expanded(child: Divider(color: Brand.line)),
        TextButton(
          onPressed: onTap,
          child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
        ),
        const Expanded(child: Divider(color: Brand.line)),
      ],
    );
