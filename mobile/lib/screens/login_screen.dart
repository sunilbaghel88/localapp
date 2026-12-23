import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../l10n/l10n.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_brand_logo.dart';
import '../widgets/auth_form.dart';
import '../widgets/language_switcher.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: _SmsLoginBody(),
    );
  }
}

class _SmsLoginBody extends StatefulWidget {
  const _SmsLoginBody();

  @override
  State<_SmsLoginBody> createState() => _SmsLoginBodyState();
}

class _SmsLoginBodyState extends State<_SmsLoginBody> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpRequested = false;
  bool _showPasswordLogin = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty || phone.length < 10) {
      _formKey.currentState?.validate();
      return;
    }
    final auth = context.read<AuthProvider>();
    auth.clearError();
    final ok = await auth.requestSmsOtp(phone, purpose: 'login');
    if (!mounted) return;
    if (ok) {
      setState(() => _otpRequested = true);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.otpSent)));
    }
  }

  Future<void> _verifyOtp() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthProvider>();
    auth.clearError();
    final ok = await auth.loginWithSmsOtp(
      _phoneController.text.trim(),
      _otpController.text.trim(),
    );
    if (!mounted) return;
    if (ok) context.go(auth.user?.defaultHomeRoute ?? '/home');
  }

  Future<void> _submitPasswordLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthProvider>();
    auth.clearError();
    final ok = await auth.login(
      _emailController.text.trim(),
      _passwordController.text,
    );
    if (!mounted) return;
    if (ok) context.go(auth.user?.defaultHomeRoute ?? '/home');
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        return SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 8, 0),
                  child: Row(
                    children: [
                      const LanguageSwitcher(compact: true),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: auth.isLoading
                            ? null
                            : () => setState(() {
                                _showPasswordLogin = !_showPasswordLogin;
                                auth.clearError();
                              }),
                        icon: Icon(
                          _showPasswordLogin
                              ? Icons.sms_outlined
                              : Icons.lock_outline,
                          size: 18,
                          color: AppColors.navy,
                        ),
                        label: Text(
                          _showPasswordLogin
                              ? context.l10n.smsLogin
                              : context.l10n.emailLogin,
                          style: const TextStyle(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 12),
                        const AppBrandLogo(height: 96),
                        const SizedBox(height: 28),
                        Text(
                          context.l10n.welcome,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _showPasswordLogin
                              ? context.l10n.loginWithEmailPassword
                              : context.l10n.loginWithMobile,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 28),
                        if (_showPasswordLogin)
                          _PasswordLoginFields(
                            emailController: _emailController,
                            passwordController: _passwordController,
                            obscurePassword: _obscurePassword,
                            onToggleObscure: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            auth: auth,
                            onSubmit: _submitPasswordLogin,
                          )
                        else
                          _SmsLoginFields(
                            phoneController: _phoneController,
                            otpController: _otpController,
                            otpRequested: _otpRequested,
                            auth: auth,
                            onSendOtp: _sendOtp,
                            onVerifyOtp: _verifyOtp,
                            onRegister: () => context.push('/register'),
                          ),
                      ],
                    ),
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

class _SmsLoginFields extends StatelessWidget {
  const _SmsLoginFields({
    required this.phoneController,
    required this.otpController,
    required this.otpRequested,
    required this.auth,
    required this.onSendOtp,
    required this.onVerifyOtp,
    required this.onRegister,
  });

  final TextEditingController phoneController;
  final TextEditingController otpController;
  final bool otpRequested;
  final AuthProvider auth;
  final VoidCallback onSendOtp;
  final VoidCallback onVerifyOtp;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthField(
          controller: phoneController,
          hintText: context.l10n.enterMobileNumberTitle,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return context.l10n.enterMobileNumber;
            }
            if (v.trim().length < 10) {
              return context.l10n.enterValid10DigitNumber;
            }
            return null;
          },
        ),
        if (otpRequested) ...[
          const SizedBox(height: 14),
          AuthField(
            controller: otpController,
            hintText: context.l10n.enterOtp,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            validator: (v) {
              if (v == null || v.trim().isEmpty) return context.l10n.enterOtp;
              if (v.trim().length != 6) return context.l10n.otpMustBe6Digits;
              return null;
            },
          ),
        ],
        if (auth.error != null) ...[
          const SizedBox(height: 12),
          Text(
            auth.error!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 20),
        if (otpRequested) ...[
          AuthPrimaryButton(
            label: context.l10n.verifyAndLogin,
            onPressed: auth.isLoading ? null : onVerifyOtp,
            loading: auth.isLoading,
          ),
          const SizedBox(height: 12),
          AuthSecondaryButton(
            label: context.l10n.resendOtp,
            onPressed: auth.isLoading ? null : onSendOtp,
          ),
        ] else ...[
          AuthPrimaryButton(
            label: context.l10n.getOtp,
            onPressed: auth.isLoading ? null : onSendOtp,
            loading: auth.isLoading,
          ),
          const SizedBox(height: 12),
          AuthSecondaryButton(
            label: context.l10n.registerYourself,
            onPressed: auth.isLoading ? null : onRegister,
          ),
        ],
      ],
    );
  }
}

class _PasswordLoginFields extends StatelessWidget {
  const _PasswordLoginFields({
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onToggleObscure,
    required this.auth,
    required this.onSubmit,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onToggleObscure;
  final AuthProvider auth;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthField(
          controller: emailController,
          hintText: context.l10n.email,
          keyboardType: TextInputType.emailAddress,
          validator: (v) {
            if (v == null || v.isEmpty) return context.l10n.enterYourEmail;
            if (!v.contains('@')) return context.l10n.enterValidEmail;
            return null;
          },
        ),
        const SizedBox(height: 14),
        AuthField(
          controller: passwordController,
          hintText: context.l10n.password,
          obscureText: obscurePassword,
          suffix: IconButton(
            icon: Icon(
              obscurePassword ? Icons.visibility_off : Icons.visibility,
              color: AppColors.muted,
            ),
            onPressed: onToggleObscure,
          ),
          validator: (v) =>
              (v == null || v.isEmpty) ? context.l10n.enterYourPassword : null,
        ),
        if (auth.error != null) ...[
          const SizedBox(height: 12),
          Text(
            auth.error!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 20),
        AuthPrimaryButton(
          label: context.l10n.loginCaps,
          onPressed: auth.isLoading ? null : onSubmit,
          loading: auth.isLoading,
        ),
      ],
    );
  }
}
