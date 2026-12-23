import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_keys.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import '../l10n/l10n.dart';
import 'app_brand_logo.dart';
import 'language_switcher.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final permissions = user?.permissions ?? const [];
    final canManageProducts = permissions.contains('view_any_product');
    final canManageOrders = permissions.contains('view_any_order');
    final canManageShops =
        permissions.contains('view_any_shop') ||
        permissions.contains('create_shop');
    final canCreateOrder = permissions.contains('create_order');
    final isPartner = user?.isPartner ?? false;
    final canAssignUserTypes = user?.canAssignUserTypes ?? false;
    final currentPath = GoRouterState.of(context).uri.path;
    final homeRoute = user?.defaultHomeRoute ?? '/home';

    return Drawer(
      backgroundColor: AppColors.background,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.surface,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                children: [
                  const AppBrandLogo(height: 56),
                  if (user != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      user.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.navy,
                      ),
                    ),
                    if (user.email.isNotEmpty)
                      Text(
                        user.email,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _item(
                    context,
                    icon: Icons.home_outlined,
                    label: context.l10n.home,
                    route: homeRoute,
                    currentPath: currentPath,
                  ),
                  _item(
                    context,
                    icon: Icons.storefront_outlined,
                    label: context.l10n.eShop,
                    route: '/eshop',
                    currentPath: currentPath,
                  ),
                  if (canCreateOrder || isPartner)
                    _item(
                      context,
                      icon: Icons.add_shopping_cart_outlined,
                      label: context.l10n.createOrder,
                      route: canCreateOrder
                          ? '/owner/orders/create'
                          : '/partner/orders/create',
                      currentPath: currentPath,
                    ),
                  if (canManageOrders)
                    _item(
                      context,
                      icon: Icons.receipt_long_outlined,
                      label: context.l10n.manageOrders,
                      route: '/owner/orders',
                      currentPath: currentPath,
                    ),
                  if (canManageOrders || canCreateOrder)
                    _item(
                      context,
                      icon: Icons.menu_book_outlined,
                      label: context.l10n.offlineBillsLedger,
                      route: '/owner/offline-bills',
                      currentPath: currentPath,
                    ),
                  _item(
                    context,
                    icon: Icons.shopping_bag_outlined,
                    label: context.l10n.myOrders,
                    route: '/orders',
                    currentPath: currentPath,
                  ),
                  if (canManageOrders)
                    _item(
                      context,
                      icon: Icons.card_giftcard_outlined,
                      label: context.l10n.rewardRedemption,
                      route: '/owner/reward-redemptions',
                      currentPath: currentPath,
                    )
                  else if (isPartner)
                    _item(
                      context,
                      icon: Icons.workspace_premium_outlined,
                      label: context.l10n.rewardRedemption,
                      route: '/partner/rewards',
                      currentPath: currentPath,
                    ),
                  if (canManageProducts)
                    _item(
                      context,
                      icon: Icons.upload_file_outlined,
                      label: context.l10n.uploadPurchaseInvoice,
                      route: '/owner/products/import',
                      currentPath: currentPath,
                    ),
                  if (canManageProducts)
                    _item(
                      context,
                      icon: Icons.history_outlined,
                      label: context.l10n.purchaseHistory,
                      route: '/owner/purchases',
                      currentPath: currentPath,
                    ),
                  if (canManageShops)
                    _item(
                      context,
                      icon: Icons.store_outlined,
                      label: context.l10n.manageShops,
                      route: '/owner/shops',
                      currentPath: currentPath,
                    ),
                  if (canManageProducts)
                    _item(
                      context,
                      icon: Icons.search,
                      label: context.l10n.productsSearch,
                      route: '/owner/products/search',
                      currentPath: currentPath,
                    ),
                  if (canManageProducts)
                    _item(
                      context,
                      icon: Icons.inventory_2_outlined,
                      label: context.l10n.manageProducts,
                      route: '/owner/products',
                      currentPath: currentPath,
                    ),
                  if (canManageProducts)
                    _item(
                      context,
                      icon: Icons.local_shipping_outlined,
                      label: context.l10n.suppliersAndMargins,
                      route: '/owner/suppliers',
                      currentPath: currentPath,
                    ),
                  if (canAssignUserTypes)
                    _item(
                      context,
                      icon: Icons.people_outline,
                      label: context.l10n.customersAndPartners,
                      route: '/owner/people',
                      currentPath: currentPath,
                    ),
                  if (canAssignUserTypes)
                    _item(
                      context,
                      icon: Icons.manage_accounts_outlined,
                      label: context.l10n.assignUserTypes,
                      route: '/owner/user-types',
                      currentPath: currentPath,
                    ),
                  if (canCreateOrder || canManageOrders || isPartner)
                    _item(
                      context,
                      icon: Icons.groups_outlined,
                      label: context.l10n.meetings,
                      route: (canCreateOrder || canManageOrders)
                          ? '/owner/meetings'
                          : '/partner/meetings',
                      currentPath: currentPath,
                    ),
                  _item(
                    context,
                    icon: Icons.photo_outlined,
                    label: context.l10n.photoGallery,
                    currentPath: currentPath,
                  ),
                  _item(
                    context,
                    icon: Icons.phone_outlined,
                    label: context.l10n.contactUs,
                    currentPath: currentPath,
                  ),
                  _item(
                    context,
                    icon: Icons.description_outlined,
                    label: context.l10n.termsAndConditions,
                    currentPath: currentPath,
                  ),
                  _item(
                    context,
                    icon: Icons.privacy_tip_outlined,
                    label: context.l10n.privacyPolicy,
                    currentPath: currentPath,
                  ),
                  const Divider(),
                  _item(
                    context,
                    icon: Icons.person_outline,
                    label: context.l10n.profile,
                    route: '/profile',
                    currentPath: currentPath,
                  ),
                  const LanguageSwitcher(),
                  ListTile(
                    leading: const Icon(Icons.logout, color: AppColors.navy),
                    title: Text(
                      context.l10n.logout,
                      style: const TextStyle(color: AppColors.text),
                    ),
                    onTap: () => _logout(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String currentPath,
    String? route,
  }) {
    final selected = route != null && currentPath == route;
    return ListTile(
      leading: Icon(icon, color: selected ? AppColors.primary : AppColors.navy),
      title: Text(
        label,
        style: TextStyle(
          color: selected ? AppColors.primary : AppColors.text,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      selected: selected,
      selectedTileColor: AppColors.primarySoft,
      onTap: () => _onItemTap(context, route: route, currentPath: currentPath),
    );
  }

  void _onItemTap(
    BuildContext context, {
    required String? route,
    required String currentPath,
  }) {
    Navigator.of(context).pop();
    if (route == null || currentPath == route) return;
    if (route == '/home' || route == '/eshop') {
      context.go(route);
    } else {
      context.push(route);
    }
  }

  Future<void> _logout(BuildContext context) async {
    final router = GoRouter.of(context);
    final auth = context.read<AuthProvider>();
    final message = context.l10n.loggedOutSuccessfully;
    Navigator.of(context).pop();
    await auth.logout();
    rootScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message)),
    );
    router.go('/login');
  }
}
