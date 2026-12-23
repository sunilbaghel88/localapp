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

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: _SmsRegisterBody(),
    );
  }
}

class _SmsRegisterBody extends StatefulWidget {
  const _SmsRegisterBody();

  @override
  State<_SmsRegisterBody> createState() => _SmsRegisterBodyState();
}

class _SmsRegisterBodyState extends State<_SmsRegisterBody> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpRequested = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _resendOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.length < 10) {
      _formKey.currentState?.validate();
      return;
    }
    final auth = context.read<AuthProvider>();
    auth.clearError();
    final ok = await auth.requestSmsOtp(phone, purpose: 'register');
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.otpSent)));
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthProvider>();
    auth.clearError();
    final phone = _phoneController.text.trim();

    if (!_otpRequested) {
      final ok = await auth.requestSmsOtp(phone, purpose: 'register');
      if (!mounted) return;
      if (ok) {
        setState(() => _otpRequested = true);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.otpSent)));
      }
      return;
    }

    final ok = await auth.registerWithSmsOtp(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      phone: phone,
      otp: _otpController.text.trim(),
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
                  padding: const EdgeInsets.fromLTRB(4, 4, 12, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.navy,
                        ),
                      ),
                      const LanguageSwitcher(compact: true),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const AppBrandLogo(height: 84),
                        const SizedBox(height: 24),
                        Text(
                          context.l10n.registerYourself,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 24),
                        AuthField(
                          controller: _firstNameController,
                          hintText: context.l10n.firstName,
                          textCapitalization: TextCapitalization.words,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? context.l10n.enterFirstName
                              : null,
                        ),
                        const SizedBox(height: 12),
                        AuthField(
                          controller: _lastNameController,
                          hintText: context.l10n.lastName,
                          textCapitalization: TextCapitalization.words,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? context.l10n.enterLastName
                              : null,
                        ),
                        const SizedBox(height: 12),
                        AuthField(
                          controller: _phoneController,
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
                        if (_otpRequested) ...[
                          const SizedBox(height: 12),
                          AuthField(
                            controller: _otpController,
                            hintText: context.l10n.enterOtp,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            validator: (v) {
                              if (!_otpRequested) return null;
                              if (v == null || v.trim().isEmpty) {
                                return context.l10n.enterOtp;
                              }
                              if (v.trim().length != 6) {
                                return context.l10n.otpMustBe6Digits;
                              }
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
                        AuthPrimaryButton(
                          label: _otpRequested
                              ? context.l10n.createAccount
                              : context.l10n.getOtp,
                          onPressed: auth.isLoading ? null : _submit,
                          loading: auth.isLoading,
                        ),
                        if (_otpRequested) ...[
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: auth.isLoading ? null : _resendOtp,
                            child: Text(
                              context.l10n.resendOtpTitle,
                              style: const TextStyle(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => context.go('/login'),
                          child: Text(
                            context.l10n.alreadyRegisteredLogin,
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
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
