import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'app_brand_logo.dart';
import 'app_drawer.dart';
import '../core/app_theme.dart';
import '../l10n/l10n.dart';
import '../providers/auth_provider.dart';

class MainScaffold extends StatelessWidget {
  const MainScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions = const [],
    this.showHomeAction = true,
    this.showNotificationAction = true,
    this.floatingActionButton,
    this.backgroundColor = AppColors.background,
  });

  final Widget body;
  final Widget? title;
  final List<Widget> actions;
  final bool showHomeAction;
  final bool showNotificationAction;
  final Widget? floatingActionButton;
  final Color? backgroundColor;

  static const _logoBarHeight = 76.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: title == null ? _logoAppBar(context) : _titledAppBar(context),
      drawer: const AppDrawer(),
      floatingActionButton: floatingActionButton,
      body: body,
    );
  }

  AppBar _titledAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.navy,
      surfaceTintColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0.4,
      centerTitle: true,
      automaticallyImplyLeading: false,
      leading: _menuButton(context),
      title: title,
      actions: _actionButtons(context),
    );
  }

  PreferredSizeWidget _logoAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(_logoBarHeight),
      child: Material(
        color: AppColors.background,
        elevation: 0.4,
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: _logoBarHeight,
            child: Row(
              children: [
                _menuButton(context),
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    child: AppBrandLogo(height: 60),
                  ),
                ),
                ..._actionButtons(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _menuButton(BuildContext context) {
    return Builder(
      builder: (context) => IconButton(
        icon: const Icon(Icons.menu),
        color: AppColors.navy,
        tooltip: context.l10n.menu,
        onPressed: () => Scaffold.of(context).openDrawer(),
      ),
    );
  }

  List<Widget> _actionButtons(BuildContext context) {
    return [
      if (showHomeAction)
        IconButton(
          icon: const Icon(Icons.home_outlined),
          color: AppColors.navy,
          tooltip: context.l10n.home,
          onPressed: () {
            final home =
                context.read<AuthProvider>().user?.defaultHomeRoute ?? '/home';
            if (GoRouterState.of(context).uri.path != home) {
              context.go(home);
            }
          },
        ),
      if (showNotificationAction)
        IconButton(
          icon: const Icon(Icons.notifications_none_outlined),
          color: AppColors.navy,
          tooltip: context.l10n.notifications,
          onPressed: () {},
        ),
      ...actions,
    ];
  }
}
