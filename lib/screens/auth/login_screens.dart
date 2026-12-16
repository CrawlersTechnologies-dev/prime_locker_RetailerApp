import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/api_config.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/brand.dart';
import '../../widgets/fields.dart';
import '../../widgets/ui.dart';
import 'auth_widgets.dart';

// =====================================================================
// Shared pieces
// =====================================================================

class _AuthHeader extends StatelessWidget {
  const _AuthHeader({this.height = 300, this.logoSize = 168, this.showBack = false});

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
              padding: const EdgeInsets.only(top: 24),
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

class _PoweredBy extends StatelessWidget {
  const _PoweredBy();

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(AppLocalizations.of(context).authPoweredBy, style: const TextStyle(fontSize: 12, color: AppColors.faint)),
          const SizedBox(height: 2),
          const Text('Prime Locker Pro', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.goldText)),
        ],
      );
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) => Row(
        children: [
          const Expanded(child: Divider(color: AppColors.line)),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(AppLocalizations.of(context).authOr, style: const TextStyle(fontSize: 12, color: AppColors.faint))),
          const Expanded(child: Divider(color: AppColors.line)),
        ],
      );
}

/// White 54 px button with an icon ("Login with username & password").
class _GhostButton extends StatelessWidget {
  const _GhostButton({required this.label, required this.icon, required this.onPressed});

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: AppColors.line2)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onPressed,
        child: SizedBox(
          height: 54,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: AppColors.ink),
              const SizedBox(width: 10),
              Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}

void _goHome(BuildContext context) => Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false);

// =====================================================================
// R-01 · Login choice
// =====================================================================

class LoginChoiceScreen extends StatelessWidget {
  const LoginChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    const _AuthHeader(height: 280),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                      child: Builder(builder: (context) {
                        final l = AppLocalizations.of(context);
                        return Column(
                        children: [
                          Text(l.authWelcome, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 2, color: AppColors.goldText)),
                          const SizedBox(height: 6),
                          Text(l.authRetailerLogin, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Text(l.authChooseSignin, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                          const SizedBox(height: 24),
                          // OTP sign-in needs an SMS API on the backend; until then only username + password.
                          if (store.otpAvailable) ...[
                            _LoginOption(
                              icon: Icons.phone_iphone_rounded,
                              tone: TileTone.blue,
                              title: l.authMobileNumber,
                              subtitle: l.authOtpBySms,
                              onTap: () => Navigator.of(context).pushNamed(Routes.loginMobile),
                            ),
                            const SizedBox(height: 12),
                          ],
                          _LoginOption(
                            icon: Icons.person_outline_rounded,
                            tone: TileTone.purple,
                            title: l.authUserPass,
                            subtitle: l.authUseStoreCreds,
                            onTap: () => Navigator.of(context).pushNamed(Routes.loginUsername),
                          ),
                        ],
                      );
                      }),
                    ),
                    const Spacer(),
                    const Padding(padding: EdgeInsets.only(bottom: 24, top: 24), child: _PoweredBy()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginOption extends StatelessWidget {
  const _LoginOption({required this.icon, required this.tone, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final TileTone tone;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
        boxShadow: AppShadows.raised,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                GradientIcon(icon, tone, size: 48),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.faint),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// R-28 · Mobile number (custom keypad)
// =====================================================================

class MobileNumberScreen extends StatefulWidget {
  const MobileNumberScreen({super.key});

  @override
  State<MobileNumberScreen> createState() => _MobileNumberScreenState();
}

class _MobileNumberScreenState extends State<MobileNumberScreen> {
  String digits = '';
  bool busy = false;
  String? error;

  void _press(String key) {
    setState(() {
      error = null;
      if (key == '<') {
        if (digits.isNotEmpty) digits = digits.substring(0, digits.length - 1);
      } else if (digits.length < 10) {
        digits += key;
      }
    });
  }

  Future<void> _submit() async {
    if (!isIndianMobile(digits)) {
      setState(() => error = AppLocalizations.of(context).authMobileError);
      return;
    }
    setState(() => busy = true);
    try {
      await store.sendOtp(digits);
      if (!mounted) return;
      Navigator.of(context).pushNamed(Routes.loginOtp, arguments: digits);
    } on AppError catch (e) {
      setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String get _display {
    if (digits.isEmpty) return '';
    if (digits.length <= 5) return digits;
    return '${digits.substring(0, 5)} ${digits.substring(5)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            TopBar(title: '', dark: false, onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(AppLocalizations.of(context).authEnterMobile, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(AppLocalizations.of(context).authSend6Code, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                    const SizedBox(height: 24),
                    Container(
                      height: 58,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.field,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: error != null ? AppColors.bad : AppColors.navy, width: 2),
                      ),
                      child: Row(
                        children: [
                          const Text('+91', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                          Container(width: 1, height: 26, margin: const EdgeInsets.symmetric(horizontal: 14), color: AppColors.line2),
                          Expanded(
                            child: Semantics(
                              label: AppLocalizations.of(context).authMobileNumber,
                              value: digits,
                              child: Text(
                                digits.isEmpty ? '98450 00000' : _display,
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, letterSpacing: 1, color: digits.isEmpty ? AppColors.faint : AppColors.ink),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (error != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(error!, style: const TextStyle(fontSize: 12, color: AppColors.bad))),
                    const SizedBox(height: 18),
                    PrimaryButton(label: AppLocalizations.of(context).authGetOtp, busy: busy, onPressed: digits.length == 10 ? _submit : null),
                    const SizedBox(height: 18),
                    const _OrDivider(),
                    const SizedBox(height: 18),
                    _GhostButton(
                      label: AppLocalizations.of(context).authLoginUserPass,
                      icon: Icons.person_outline_rounded,
                      onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.loginUsername),
                    ),
                  ],
                ),
              ),
            ),
            _Keypad(onKey: _press),
          ],
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onKey});

  final ValueChanged<String> onKey;

  static const _keys = [
    ['1', ''], ['2', 'ABC'], ['3', 'DEF'],
    ['4', 'GHI'], ['5', 'JKL'], ['6', 'MNO'],
    ['7', 'PQRS'], ['8', 'TUV'], ['9', 'WXYZ'],
    ['', ''], ['0', ''], ['<', ''],
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.field,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 2.4,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        children: _keys.map((k) {
          if (k[0].isEmpty) return const SizedBox.shrink();
          final isBack = k[0] == '<';
          return Material(
            color: isBack ? Colors.transparent : AppColors.white,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => onKey(k[0]),
              child: Center(
                child: isBack
                    ? const Icon(Icons.backspace_outlined, color: AppColors.ink, semanticLabel: 'Delete')
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(k[0], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, height: 1.1)),
                          if (k[1].isNotEmpty) Text(k[1], style: const TextStyle(fontSize: 9, letterSpacing: 1.5, color: AppColors.muted)),
                        ],
                      ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// =====================================================================
// R-07 · Verify OTP
// =====================================================================

class VerifyOtpScreen extends StatefulWidget {
  const VerifyOtpScreen({super.key, required this.mobile});

  final String mobile;

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final controller = TextEditingController();
  final focus = FocusNode();
  Timer? timer;
  int secondsLeft = 45;
  bool busy = false;
  String? error;

  @override
  void initState() {
    super.initState();
    _startTimer();
    focus.addListener(() {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => focus.requestFocus());
  }

  void _startTimer() {
    timer?.cancel();
    secondsLeft = 45;
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => secondsLeft = secondsLeft > 0 ? secondsLeft - 1 : 0);
      if (secondsLeft == 0) t.cancel();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    focus.dispose();
    super.dispose();
  }

  Future<void> _resend() async {
    try {
      await store.sendOtp(widget.mobile);
      if (!mounted) return;
      setState(_startTimer);
      showToast(context, AppLocalizations.of(context).authNewCodeSent.replaceAll('%m%', formatMobile(widget.mobile)));
    } on AppError catch (e) {
      if (mounted) showToast(context, e.message, error: true);
    }
  }

  Future<void> _verify() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await store.verifyOtp(widget.mobile, controller.text);
      if (!mounted) return;
      // First-time users (no MPIN yet) are offered a quick MPIN; returning users go home.
      final (_, hasMpin) = await store.loginHint();
      if (!mounted) return;
      if (!hasMpin) {
        Navigator.of(context).pushNamedAndRemoveUntil(Routes.mpinSetup, (_) => false, arguments: true);
      } else {
        _goHome(context);
      }
    } on AppError catch (e) {
      setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final code = controller.text;
    final mm = (secondsLeft ~/ 60).toString().padLeft(2, '0');
    final ss = (secondsLeft % 60).toString().padLeft(2, '0');
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _AuthHeader(height: 220, logoSize: 120, showBack: true),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l.authVerifyOtp, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(l.authCodeSentTo.replaceAll('%m%', formatMobile(widget.mobile)), textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                    const SizedBox(height: 24),
                    Text(l.authEnter6Code, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.ink2)),
                    const SizedBox(height: 8),
                    // Six boxes drawn over one invisible text field (keeps paste and SMS autofill working).
                    SizedBox(
                      height: 56,
                      child: Stack(
                        children: [
                          Row(
                            children: List.generate(6, (i) {
                              final filled = i < code.length;
                              final active = i == code.length && focus.hasFocus;
                              return Expanded(
                                child: Container(
                                  margin: EdgeInsets.only(right: i == 5 ? 0 : 8),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.field,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: error != null ? AppColors.bad : (active || filled ? AppColors.navy : AppColors.line2),
                                      width: active ? 2 : 1,
                                    ),
                                  ),
                                  child: Text(filled ? code[i] : '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                                ),
                              );
                            }),
                          ),
                          Positioned.fill(
                            child: Opacity(
                              opacity: 0,
                              child: TextField(
                                controller: controller,
                                focusNode: focus,
                                keyboardType: TextInputType.number,
                                autofillHints: const [AutofillHints.oneTimeCode],
                                inputFormatters: digitsOnly(6),
                                showCursor: false,
                                onChanged: (v) {
                                  setState(() => error = null);
                                  if (v.length == 6) _verify();
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(error!, style: const TextStyle(fontSize: 12, color: AppColors.bad))),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: secondsLeft > 0
                              ? Text.rich(TextSpan(
                                  text: l.authResendIn,
                                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                                  children: [TextSpan(text: '$mm:$ss', style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink))],
                                ))
                              : Text(l.authAskNewCode, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.loginMobile),
                          child: Text(l.authChangeNumber, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.blue)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    PrimaryButton(label: l.authVerifySignin, busy: busy, onPressed: code.length == 6 ? _verify : null),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(l.authDidntReceive, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                        TextButton(
                          onPressed: secondsLeft == 0 ? _resend : null,
                          child: Text(l.authResend, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                    if (ApiConfig.useMock)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(l.authDemoOtp, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.faint)),
                      ),
                    const SizedBox(height: 24),
                    const _PoweredBy(),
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

// =====================================================================
// R-29 · Username & password
// =====================================================================

class UsernameLoginScreen extends StatefulWidget {
  const UsernameLoginScreen({super.key});

  @override
  State<UsernameLoginScreen> createState() => _UsernameLoginScreenState();
}

enum _LoginMode { username, mobile }

class _UsernameLoginScreenState extends State<UsernameLoginScreen> {
  final user = TextEditingController(text: ApiConfig.useMock ? 'srimobiles' : '');
  final pass = TextEditingController();
  final mobile = TextEditingController();
  _LoginMode mode = _LoginMode.username;
  bool hide = true;
  bool remember = true;
  bool busy = false;
  String? error;

  @override
  void dispose() {
    user.dispose();
    pass.dispose();
    mobile.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await store.loginWithPassword(user.text, pass.text);
      if (!mounted) return;
      // First-time users (no MPIN yet) are offered a quick MPIN; returning users go home.
      final (_, hasMpin) = await store.loginHint();
      if (!mounted) return;
      if (!hasMpin) {
        Navigator.of(context).pushNamedAndRemoveUntil(Routes.mpinSetup, (_) => false, arguments: true);
      } else {
        _goHome(context);
      }
    } on AppError catch (e) {
      setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _getOtp() async {
    FocusScope.of(context).unfocus();
    final digits = digitsOf(mobile.text);
    if (digits.length != 10 || !RegExp(r'^[6-9]').hasMatch(digits)) {
      setState(() => error = AppLocalizations.of(context).authMobileError);
      return;
    }
    setState(() {
      error = null;
      busy = true;
    });
    try {
      await store.sendOtp(digits); // actually request the OTP before opening the verify screen
      if (!mounted) return;
      Navigator.of(context).pushNamed(Routes.loginOtp, arguments: digits);
    } on AppError catch (e) {
      setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _switchMode(_LoginMode m) => setState(() {
        mode = m;
        error = null;
      });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isUser = mode == _LoginMode.username;
    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          AuthLogo(size: 116, tagline: l.authTagline),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
            decoration: BoxDecoration(
              gradient: Brand.cardGradient,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Brand.gold, width: 1.3),
              boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 16, offset: Offset(0, 6))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.badge_outlined, color: Brand.gold, size: 24),
                    const SizedBox(width: 10),
                    Text(l.authLoginAccount, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(l.authAccessDashboard, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13.5, color: Brand.sub)),
                const SizedBox(height: 18),
                _toggle(isUser),
                const SizedBox(height: 18),
                if (error != null) AuthError(error!),
                if (isUser) ..._usernameFields() else ..._mobileFields(),
                const SizedBox(height: 18),
                if (isUser)
                  GoldSolidButton(label: l.authLogin, icon: Icons.login_rounded, busy: busy, onPressed: _login)
                else
                  GoldSolidButton(label: l.authGetOtp, icon: Icons.sms_outlined, onPressed: _getOtp),
                const SizedBox(height: 16),
                _orDivider(),
                const SizedBox(height: 16),
                GhostButton(
                  label: isUser ? l.authLoginMobile : l.authLoginUsername,
                  icon: isUser ? Icons.smartphone_rounded : Icons.person_outline_rounded,
                  onPressed: () => _switchMode(isUser ? _LoginMode.mobile : _LoginMode.username),
                ),
                const SizedBox(height: 18),
                _featureRow(),
              ],
            ),
          ),
          if (ApiConfig.useMock)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(l.authDemoPass, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Brand.sub)),
            ),
        ],
      ),
    );
  }

  Widget _toggle(bool isUser) {
    Widget seg(String label, IconData icon, bool active, VoidCallback onTap) => Expanded(
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(gradient: active ? Brand.goldGradient : null, borderRadius: BorderRadius.circular(10)),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(icon, size: 18, color: active ? const Color(0xFF071735) : Colors.white),
                const SizedBox(width: 7),
                Text(label, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: active ? const Color(0xFF071735) : Colors.white)),
              ]),
            ),
          ),
        );
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: Brand.cardDeep, borderRadius: BorderRadius.circular(12), border: Border.all(color: Brand.borderSoft)),
      child: Row(children: [
        seg(l.authUsernameLogin, Icons.person_rounded, isUser, () => _switchMode(_LoginMode.username)),
        seg(l.authMobileLoginSeg, Icons.smartphone_rounded, !isUser, () => _switchMode(_LoginMode.mobile)),
      ]),
    );
  }

  List<Widget> _usernameFields() {
    final l = AppLocalizations.of(context);
    return [
        AuthFieldLabel(l.authUsername, Icons.person_outline_rounded),
        AuthTextField(
          controller: user,
          hint: l.authUserHint,
          icon: Icons.mail_outline_rounded,
          autofillHints: const [AutofillHints.username],
        ),
        const SizedBox(height: 14),
        AuthFieldLabel(l.authPassword, Icons.lock_outline_rounded),
        AuthTextField(
          controller: pass,
          hint: l.authPassHint,
          icon: Icons.lock_outline_rounded,
          obscure: hide,
          autofillHints: const [AutofillHints.password],
          suffix: IconButton(
            onPressed: () => setState(() => hide = !hide),
            icon: Icon(hide ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: Brand.sub, size: 20),
          ),
        ),
        const SizedBox(height: 8),
        Row(children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: remember,
              onChanged: (v) => setState(() => remember = v ?? false),
              activeColor: Brand.gold,
              checkColor: const Color(0xFF071735),
              side: const BorderSide(color: Brand.gold, width: 1.5),
            ),
          ),
          const SizedBox(width: 8),
          Text(l.authRememberMe, style: const TextStyle(fontSize: 13.5, color: Brand.sub)),
          const Spacer(),
          GestureDetector(
            onTap: () => Navigator.of(context).pushNamed(Routes.forgotPassword, arguments: isIndianMobile(user.text) ? user.text : null),
            child: Text(l.authForgot, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Brand.gold)),
          ),
        ]),
      ];
  }

  List<Widget> _mobileFields() {
    final l = AppLocalizations.of(context);
    return [
        AuthFieldLabel(l.authMobileNumber, Icons.smartphone_rounded),
        AuthTextField(
          controller: mobile,
          hint: l.authMobileHint,
          icon: Icons.phone_iphone_rounded,
          keyboardType: TextInputType.phone,
          inputFormatters: digitsOnly(10),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 2),
          child: Text(l.authSendOtpThisNum, style: const TextStyle(fontSize: 12.5, color: Brand.sub)),
        ),
      ];
  }

  Widget _orDivider() => Row(children: [
        const Expanded(child: Divider(color: Brand.line)),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(AppLocalizations.of(context).authOr, style: const TextStyle(fontSize: 12, color: Brand.sub))),
        const Expanded(child: Divider(color: Brand.line)),
      ]);

  Widget _featureRow() {
    final l = AppLocalizations.of(context);
    Widget f(IconData icon, String l1, String l2) => Expanded(
          child: Column(children: [
            Icon(icon, color: Brand.gold, size: 24),
            const SizedBox(height: 6),
            Text(l1, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
            Text(l2, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
          ]),
        );
    return Container(
      padding: const EdgeInsets.only(top: 16),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Brand.borderSoft))),
      child: Row(children: [
        f(Icons.lock_outline_rounded, l.authFeatDevice, l.authFeatLockUnlock),
        f(Icons.location_on_outlined, l.authFeatLive, l.authFeatLocation),
        f(Icons.phonelink_lock_outlined, l.authFeatApp, l.authFeatProtection),
        f(Icons.cloud_outlined, l.authFeatEmi, l.authFeatSecurity),
      ]),
    );
  }
}
