import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/app_keys.dart';
import '../l10n/l10n.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../widgets/language_switcher.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _displayEmail(String email) {
    if (email.endsWith('@phone.localapp')) return '';
    return email;
  }

  String _subtitle(User user) {
    final email = _displayEmail(user.email);
    final phone = (user.phone ?? '').trim();
    if (email.isNotEmpty && phone.isNotEmpty) return '$email\n$phone';
    if (email.isNotEmpty) return email;
    if (phone.isNotEmpty) return phone;
    return '';
  }

  Future<void> _openEditDialog(BuildContext context, User user) async {
    final name = TextEditingController(text: user.name);
    final email = TextEditingController(text: _displayEmail(user.email));
    final phone = TextEditingController(text: user.phone ?? '');
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        var saving = false;
        return StatefulBuilder(
          builder: (ctx, setDlg) {
            Future<void> save() async {
              if (saving) return;
              if (!(formKey.currentState?.validate() ?? false)) return;
              setDlg(() => saving = true);
              final auth = context.read<AuthProvider>();
              final ok = await auth.updateProfile(
                name: name.text.trim(),
                email: email.text.trim(),
                phone: phone.text.trim(),
              );
              if (!ctx.mounted) return;
              if (ok) {
                Navigator.of(dialogContext).pop();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.l10n.profileUpdated)),
                  );
                }
              } else {
                setDlg(() => saving = false);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        auth.error ?? context.l10n.couldNotUpdateProfile,
                      ),
                    ),
                  );
                }
              }
            }

            return AlertDialog(
              title: Text(context.l10n.editProfile),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: SizedBox(
                    width: MediaQuery.sizeOf(context).width < 560
                        ? double.maxFinite
                        : 400,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: name,
                          enabled: !saving,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: context.l10n.nameRequired,
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return context.l10n.enterYourName;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: email,
                          enabled: !saving,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: context.l10n.email,
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) {
                            final value = (v ?? '').trim();
                            if (value.isEmpty) return null;
                            if (!value.contains('@') || !value.contains('.')) {
                              return context.l10n.enterValidEmail;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: phone,
                          enabled: !saving,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          decoration: InputDecoration(
                            labelText: context.l10n.mobileRequired,
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().length < 10) {
                              return context.l10n.enterValidMobile;
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: Text(context.l10n.cancel),
                ),
                FilledButton(
                  onPressed: saving ? null : save,
                  child: saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(context.l10n.save),
                ),
              ],
            );
          },
        );
      },
    );

    name.dispose();
    email.dispose();
    phone.dispose();
  }

  Future<void> _openResetPasswordDialog(BuildContext context) async {
    final currentPassword = TextEditingController();
    final password = TextEditingController();
    final password2 = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var obscureCurrent = true;
    var obscureNew = true;
    var obscureConfirm = true;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        var saving = false;
        return StatefulBuilder(
          builder: (ctx, setDlg) {
            Future<void> save() async {
              if (saving) return;
              if (!(formKey.currentState?.validate() ?? false)) return;
              setDlg(() => saving = true);
              final auth = context.read<AuthProvider>();
              final ok = await auth.updatePassword(
                currentPassword: currentPassword.text,
                password: password.text,
                passwordConfirmation: password2.text,
              );
              if (!ctx.mounted) return;
              if (ok) {
                Navigator.of(dialogContext).pop();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.l10n.passwordUpdated)),
                  );
                }
              } else {
                setDlg(() => saving = false);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        auth.error ?? context.l10n.couldNotUpdatePassword,
                      ),
                    ),
                  );
                }
              }
            }

            return AlertDialog(
              title: Text(context.l10n.resetPassword),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: SizedBox(
                    width: MediaQuery.sizeOf(context).width < 560
                        ? double.maxFinite
                        : 400,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: currentPassword,
                          enabled: !saving,
                          obscureText: obscureCurrent,
                          decoration: InputDecoration(
                            labelText: context.l10n.currentPasswordRequired,
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: Icon(
                                obscureCurrent
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () => setDlg(
                                () => obscureCurrent = !obscureCurrent,
                              ),
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return context.l10n.enterCurrentPassword;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: password,
                          enabled: !saving,
                          obscureText: obscureNew,
                          decoration: InputDecoration(
                            labelText: context.l10n.newPasswordRequired,
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: Icon(
                                obscureNew
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () =>
                                  setDlg(() => obscureNew = !obscureNew),
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.length < 8) {
                              return context.l10n.useAtLeast8Characters;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: password2,
                          enabled: !saving,
                          obscureText: obscureConfirm,
                          decoration: InputDecoration(
                            labelText: context.l10n.confirmNewPasswordRequired,
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: Icon(
                                obscureConfirm
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () => setDlg(
                                () => obscureConfirm = !obscureConfirm,
                              ),
                            ),
                          ),
                          validator: (v) {
                            if (v != password.text) {
                              return context.l10n.passwordsDoNotMatch;
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: Text(context.l10n.cancel),
                ),
                FilledButton(
                  onPressed: saving ? null : save,
                  child: saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(context.l10n.save),
                ),
              ],
            );
          },
        );
      },
    );

    currentPassword.dispose();
    password.dispose();
    password2.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.profile)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(context.l10n.pleaseLoginProfile),
              FilledButton(
                onPressed: () => context.push('/login'),
                child: Text(context.l10n.login),
              ),
            ],
          ),
        ),
      );
    }
    final user = auth.user!;
    final permissions = user.permissions ?? const [];
    final canManageProducts = permissions.contains('view_any_product');
    final canManageOrders = permissions.contains('view_any_order');
    final canManageShops =
        permissions.contains('view_any_shop') ||
        permissions.contains('create_shop');
    final canAssignUserTypes = user.canAssignUserTypes;
    final subtitle = _subtitle(user);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.profile)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                ),
              ),
              title: Text(user.name),
              subtitle: subtitle.isEmpty ? null : Text(subtitle),
              isThreeLine: subtitle.contains('\n'),
              trailing: IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: context.l10n.editProfile,
                onPressed: () => _openEditDialog(context, user),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const LanguageSwitcher(),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(context.l10n.addresses),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/addresses'),
          ),
          ListTile(
            leading: const Icon(Icons.shopping_bag_outlined),
            title: Text(
              canManageOrders
                  ? context.l10n.manageOrders
                  : context.l10n.myOrders,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                context.push(canManageOrders ? '/owner/orders' : '/orders'),
          ),
          if (canManageShops)
            ListTile(
              leading: const Icon(Icons.storefront_outlined),
              title: Text(context.l10n.manageShops),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/owner/shops'),
            ),
          if (canAssignUserTypes)
            ListTile(
              leading: const Icon(Icons.people_outline),
              title: Text(context.l10n.customersAndPartners),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/owner/people'),
            ),
          if (canManageProducts) ...[
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: Text(context.l10n.manageProducts),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/owner/products'),
            ),
          ],
          const Divider(),
          ListTile(
            leading: const Icon(Icons.lock_reset_outlined),
            title: Text(context.l10n.resetPassword),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openResetPasswordDialog(context),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(context.l10n.logout),
            onTap: () async {
              await auth.logout();
              if (!context.mounted) return;
              rootScaffoldMessengerKey.currentState?.showSnackBar(
                SnackBar(content: Text(context.l10n.loggedOutSuccessfully)),
              );
              context.go('/login');
            },
          ),
        ],
      ),
    );
  }
}
