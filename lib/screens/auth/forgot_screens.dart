import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/errors.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/fields.dart';
import '../../widgets/ui.dart';
import 'mpin_screens.dart' show AuthLogoHeader;

// =====================================================================
// Forgot password — mobile -> OTP + new password
// =====================================================================

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.mobile});

  final String? mobile;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final TextEditingController mobile = TextEditingController(text: widget.mobile ?? '');
  final otp = TextEditingController();
  final pass = TextEditingController();
  final confirm = TextEditingController();
  bool sent = false;
  bool hide = true;
  bool busy = false;
  String? error;

  @override
  void dispose() {
    mobile.dispose();
    otp.dispose();
    pass.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await store.passwordResetRequest(mobile.text);
      if (!mounted) return;
      setState(() => sent = true);
      showToast(context, AppLocalizations.of(context).authCodeSentTo.replaceAll('%m%', formatMobile(mobile.text)));
    } on AppError catch (e) {
      setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _reset() async {
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await store.passwordResetConfirm(mobile.text, otp.text, pass.text, confirm.text);
      if (!mounted) return;
      showToast(context, AppLocalizations.of(context).authPasswordChanged);
      Navigator.of(context).pushNamedAndRemoveUntil(Routes.loginUsername, (_) => false);
    } on AppError catch (e) {
      setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthLogoHeader(height: 200, logoSize: 110, showBack: true),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Builder(builder: (context) {
                  final l = AppLocalizations.of(context);
                  return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l.authResetPassword, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(sent ? l.authEnterCodeNewPass : l.authSmsCodeRegistered,
                        textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                    const SizedBox(height: 24),
                    if (error != null) ...[NoteBox(tone: Tone.bad, text: error!, icon: Icons.error_outline_rounded), const SizedBox(height: 14)],
                    AppField(
                      label: l.authMobileNumber,
                      controller: mobile,
                      keyboardType: TextInputType.phone,
                      prefixText: '+91  ',
                      enabled: !sent,
                      inputFormatters: digitsOnly(10),
                      onChanged: (_) => setState(() => error = null),
                    ),
                    if (!sent) ...[
                      const SizedBox(height: 18),
                      PrimaryButton(label: l.authSendCode, busy: busy, onPressed: _sendCode),
                    ] else ...[
                      const SizedBox(height: 14),
                      AppField(
                        label: l.authOtp,
                        controller: otp,
                        keyboardType: TextInputType.number,
                        inputFormatters: digitsOnly(6),
                        hint: l.auth6DigitCode,
                        onChanged: (_) => setState(() => error = null),
                      ),
                      const SizedBox(height: 14),
                      AppField(
                        label: l.authNewPassword,
                        controller: pass,
                        obscure: hide,
                        onChanged: (_) => setState(() => error = null),
                        suffix: IconButton(
                          tooltip: hide ? l.authShow : l.authHide,
                          onPressed: () => setState(() => hide = !hide),
                          icon: Icon(hide ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: AppColors.muted),
                        ),
                      ),
                      const SizedBox(height: 14),
                      AppField(label: l.authConfirmPassword, controller: confirm, obscure: hide, onChanged: (_) => setState(() => error = null)),
                      const SizedBox(height: 18),
                      PrimaryButton(label: l.authResetPassword, busy: busy, onPressed: _reset),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: busy ? null : _sendCode,
                        child: Text(l.authResendCode, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ],
                );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// Forgot MPIN — mobile -> OTP + new MPIN
// =====================================================================

class ForgotMpinScreen extends StatefulWidget {
  const ForgotMpinScreen({super.key, this.mobile});

  final String? mobile;

  @override
  State<ForgotMpinScreen> createState() => _ForgotMpinScreenState();
}

class _ForgotMpinScreenState extends State<ForgotMpinScreen> {
  late final TextEditingController mobile = TextEditingController(text: widget.mobile ?? '');
  final otp = TextEditingController();
  final pin = TextEditingController();
  final confirm = TextEditingController();
  bool sent = false;
  bool hide = true;
  bool busy = false;
  String? error;

  @override
  void dispose() {
    mobile.dispose();
    otp.dispose();
    pin.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await store.mpinForgot(mobile.text);
      if (!mounted) return;
      setState(() => sent = true);
      showToast(context, AppLocalizations.of(context).authCodeSentTo.replaceAll('%m%', formatMobile(mobile.text)));
    } on AppError catch (e) {
      setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _reset() async {
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await store.mpinReset(mobile.text, otp.text, pin.text, confirm.text);
      if (!mounted) return;
      showToast(context, AppLocalizations.of(context).authMpinChanged);
      Navigator.of(context).pushNamedAndRemoveUntil(Routes.loginMpin, (_) => false, arguments: mobile.text.trim());
    } on AppError catch (e) {
      setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthLogoHeader(height: 200, logoSize: 110, showBack: true),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l.authResetMpin, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(sent ? l.authEnterCodeNewMpin : l.authSmsCodeRegistered,
                        textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                    const SizedBox(height: 24),
                    if (error != null) ...[NoteBox(tone: Tone.bad, text: error!, icon: Icons.error_outline_rounded), const SizedBox(height: 14)],
                    AppField(
                      label: l.authMobileNumber,
                      controller: mobile,
                      keyboardType: TextInputType.phone,
                      prefixText: '+91  ',
                      enabled: !sent,
                      inputFormatters: digitsOnly(10),
                      onChanged: (_) => setState(() => error = null),
                    ),
                    if (!sent) ...[
                      const SizedBox(height: 18),
                      PrimaryButton(label: l.authSendCode, busy: busy, onPressed: _sendCode),
                    ] else ...[
                      const SizedBox(height: 14),
                      AppField(
                        label: l.authOtp,
                        controller: otp,
                        keyboardType: TextInputType.number,
                        inputFormatters: digitsOnly(6),
                        hint: l.auth6DigitCode,
                        onChanged: (_) => setState(() => error = null),
                      ),
                      const SizedBox(height: 14),
                      AppField(
                        label: l.authNewMpin,
                        controller: pin,
                        obscure: hide,
                        keyboardType: TextInputType.number,
                        inputFormatters: digitsOnly(6),
                        hint: l.auth4Digits,
                        onChanged: (_) => setState(() => error = null),
                        suffix: IconButton(
                          tooltip: hide ? l.authShow : l.authHide,
                          onPressed: () => setState(() => hide = !hide),
                          icon: Icon(hide ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: AppColors.muted),
                        ),
                      ),
                      const SizedBox(height: 14),
                      AppField(
                        label: l.authConfirmMpin,
                        controller: confirm,
                        obscure: hide,
                        keyboardType: TextInputType.number,
                        inputFormatters: digitsOnly(6),
                        onChanged: (_) => setState(() => error = null),
                      ),
                      const SizedBox(height: 18),
                      PrimaryButton(label: l.authResetMpin, busy: busy, onPressed: _reset),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: busy ? null : _sendCode,
                        child: Text(l.authResendCode, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    ],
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
