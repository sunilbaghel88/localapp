import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/eshop_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/products_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/order_detail_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/addresses_screen.dart';
import 'screens/shop_owner_products_screen.dart';
import 'screens/shop_owner_product_search_screen.dart';
import 'screens/shop_owner_product_detail_screen.dart';
import 'screens/shop_owner_product_form_screen.dart';
import 'screens/shop_owner_import_invoice_screen.dart';
import 'screens/shop_owner_suppliers_screen.dart';
import 'screens/shop_owner_supplier_form_screen.dart';
import 'screens/shop_owner_purchases_screen.dart';
import 'screens/shop_owner_purchase_detail_screen.dart';
import 'screens/shop_owner_orders_screen.dart';
import 'screens/shop_owner_order_detail_screen.dart';
import 'screens/shop_owner_create_order_screen.dart';
import 'screens/shop_owner_offline_bills_screen.dart';
import 'screens/shop_owner_offline_bill_form_screen.dart';
import 'screens/shop_owner_offline_bill_detail_screen.dart';
import 'screens/shop_owner_offline_bill_dues_screen.dart';
import 'screens/shop_owner_reward_redemptions_screen.dart';
import 'screens/shop_owner_user_types_screen.dart';
import 'screens/shop_owner_people_screen.dart';
import 'screens/shop_owner_bulk_sms_history_screen.dart';
import 'screens/shop_owner_person_form_screen.dart';
import 'screens/shop_owner_shops_screen.dart';
import 'screens/shop_owner_shop_form_screen.dart';
import 'screens/partner_rewards_screen.dart';
import 'screens/partner_reward_grant_detail_screen.dart';
import 'screens/partner_create_order_screen.dart';
import 'screens/meetings_screen.dart';
import 'screens/meeting_form_screen.dart';
import 'screens/meeting_detail_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter(BuildContext context) {
  final auth = context.read<AuthProvider>();
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    redirect: (context, state) {
      final isAuth = auth.isAuthenticated;
      final isPartnerRoute =
          state.matchedLocation.startsWith('/partner') ||
          state.matchedLocation.startsWith('/electrician');
      final isOwnerRoute = state.matchedLocation.startsWith('/owner');
      final isAuthRoute =
          state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';
      final isSplash = state.matchedLocation == '/';
      if (isSplash) return null;
      if (auth.isLoading) return null;
      if (!isAuth &&
          (state.matchedLocation == '/home' ||
              state.matchedLocation == '/eshop' ||
              state.matchedLocation.startsWith('/cart') ||
              state.matchedLocation.startsWith('/checkout') ||
              state.matchedLocation.startsWith('/orders') ||
              state.matchedLocation.startsWith('/owner') ||
              state.matchedLocation.startsWith('/partner') ||
              state.matchedLocation.startsWith('/electrician') ||
              state.matchedLocation.startsWith('/profile') ||
              state.matchedLocation.startsWith('/addresses'))) {
        return '/login';
      }
      if (isAuth && isAuthRoute) {
        return auth.user?.defaultHomeRoute ?? '/home';
      }
      if (isAuth &&
          state.matchedLocation == '/home' &&
          (auth.user?.isCustomer ?? false)) {
        return '/eshop';
      }

      if (isOwnerRoute && isAuth) {
        final permissions = auth.user?.permissions ?? const [];
        final canAccessOwner =
            permissions.contains('view_any_product') ||
            permissions.contains('view_any_order') ||
            permissions.contains('create_order') ||
            permissions.contains('view_any_shop') ||
            permissions.contains('create_shop') ||
            (auth.user?.canAssignUserTypes ?? false);
        if (!canAccessOwner) return '/home';
        if ((state.matchedLocation == '/owner/user-types' ||
                state.matchedLocation.startsWith('/owner/people')) &&
            !(auth.user?.canAssignUserTypes ?? false)) {
          return '/home';
        }
        if (state.matchedLocation.startsWith('/owner/shops') &&
            !permissions.contains('view_any_shop') &&
            !permissions.contains('create_shop') &&
            !permissions.contains('update_shop')) {
          return '/home';
        }
        if (state.matchedLocation == '/owner/shops/create' &&
            !permissions.contains('create_shop')) {
          return '/owner/shops';
        }
        if (state.matchedLocation == '/owner/orders/create' &&
            !permissions.contains('create_order')) {
          return '/owner/orders';
        }
        if (state.matchedLocation.startsWith('/owner/offline-bills')) {
          if (!permissions.contains('view_any_order') &&
              !permissions.contains('create_order')) {
            return '/home';
          }
          if (state.matchedLocation == '/owner/offline-bills/create' &&
              !permissions.contains('create_order')) {
            return '/owner/offline-bills';
          }
        }
        if (state.matchedLocation.startsWith('/owner/meetings')) {
          if (!permissions.contains('view_any_order') &&
              !permissions.contains('create_order')) {
            return '/home';
          }
          if (state.matchedLocation == '/owner/meetings/create' &&
              !permissions.contains('create_order')) {
            return '/owner/meetings';
          }
        }
      }

      if (isPartnerRoute && isAuth) {
        final isPartner = auth.user?.isPartner ?? false;
        if (!isPartner) return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
      GoRoute(path: '/eshop', builder: (_, _) => const EshopScreen()),
      GoRoute(
        path: '/products',
        builder: (_, _) => const ProductsScreen(),
        routes: [
          GoRoute(
            path: ':slug',
            builder: (context, state) {
              final slug = state.pathParameters['slug']!;
              return ProductDetailScreen(slug: slug);
            },
          ),
        ],
      ),
      GoRoute(path: '/cart', builder: (_, _) => const CartScreen()),
      GoRoute(path: '/checkout', builder: (_, _) => const CheckoutScreen()),
      GoRoute(
        path: '/orders',
        builder: (_, _) => const OrdersScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
              return OrderDetailScreen(orderId: id);
            },
          ),
        ],
      ),
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      GoRoute(path: '/addresses', builder: (_, _) => const AddressesScreen()),
      GoRoute(
        path: '/owner/shops',
        builder: (context, state) => const ShopOwnerShopsScreen(),
      ),
      GoRoute(
        path: '/owner/shops/create',
        builder: (context, state) =>
            const ShopOwnerShopFormScreen(shopId: null),
      ),
      GoRoute(
        path: '/owner/shops/:id/edit',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
          return ShopOwnerShopFormScreen(shopId: id);
        },
      ),
      GoRoute(
        path: '/owner/products',
        builder: (context, state) => const ShopOwnerProductsScreen(),
      ),
      GoRoute(
        path: '/owner/products/search',
        builder: (context, state) => const ShopOwnerProductSearchScreen(),
      ),
      GoRoute(
        path: '/owner/suppliers',
        builder: (context, state) => const ShopOwnerSuppliersScreen(),
      ),
      GoRoute(
        path: '/owner/suppliers/create',
        builder: (context, state) {
          final shopId = int.tryParse(
            state.uri.queryParameters['shop_id'] ?? '',
          );
          return ShopOwnerSupplierFormScreen(supplierId: null, shopId: shopId);
        },
      ),
      GoRoute(
        path: '/owner/suppliers/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
          return ShopOwnerSupplierFormScreen(supplierId: id);
        },
      ),
      GoRoute(
        path: '/owner/products/create',
        builder: (context, state) =>
            const ShopOwnerProductFormScreen(productId: null),
      ),
      GoRoute(
        path: '/owner/products/import',
        builder: (context, state) => const ShopOwnerImportInvoiceScreen(),
      ),
      GoRoute(
        path: '/owner/purchases',
        builder: (context, state) => const ShopOwnerPurchasesScreen(),
      ),
      GoRoute(
        path: '/owner/purchases/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
          return ShopOwnerPurchaseDetailScreen(invoiceId: id);
        },
      ),
      GoRoute(
        path: '/owner/products/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
          return ShopOwnerProductDetailScreen(productId: id);
        },
      ),
      GoRoute(
        path: '/owner/products/:id/edit',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
          return ShopOwnerProductFormScreen(productId: id);
        },
      ),
      GoRoute(
        path: '/owner/orders',
        builder: (context, state) => const ShopOwnerOrdersScreen(),
      ),
      GoRoute(
        path: '/owner/reward-redemptions',
        builder: (context, state) => const ShopOwnerRewardRedemptionsScreen(),
      ),
      GoRoute(
        path: '/owner/user-types',
        builder: (context, state) => const ShopOwnerUserTypesScreen(),
      ),
      GoRoute(
        path: '/owner/people',
        builder: (context, state) => const ShopOwnerPeopleScreen(),
      ),
      GoRoute(
        path: '/owner/people/sms-history',
        builder: (context, state) => const ShopOwnerBulkSmsHistoryScreen(),
      ),
      GoRoute(
        path: '/owner/people/sms-history/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
          return ShopOwnerBulkSmsBatchScreen(batchId: id);
        },
      ),
      GoRoute(
        path: '/owner/people/create',
        builder: (context, state) => ShopOwnerPersonFormScreen(
          kind: state.uri.queryParameters['kind'] ?? 'customer',
          userId: null,
        ),
      ),
      GoRoute(
        path: '/owner/people/:id/edit',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
          return ShopOwnerPersonFormScreen(kind: 'customer', userId: id);
        },
      ),
      GoRoute(
        path: '/owner/orders/create',
        builder: (context, state) => const ShopOwnerCreateOrderScreen(),
      ),
      GoRoute(
        path: '/owner/offline-bills',
        builder: (context, state) => const ShopOwnerOfflineBillsScreen(),
      ),
      GoRoute(
        path: '/owner/offline-bills/create',
        builder: (context, state) => const ShopOwnerOfflineBillFormScreen(),
      ),
      GoRoute(
        path: '/owner/offline-bills/dues',
        builder: (context, state) => const ShopOwnerOfflineBillDuesScreen(),
      ),
      GoRoute(
        path: '/owner/offline-bills/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
          return ShopOwnerOfflineBillDetailScreen(billId: id);
        },
      ),
      GoRoute(
        path: '/owner/orders/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
          return ShopOwnerOrderDetailScreen(orderId: id);
        },
      ),
      GoRoute(
        path: '/owner/meetings',
        builder: (context, state) => const MeetingsScreen(isOwner: true),
      ),
      GoRoute(
        path: '/owner/meetings/create',
        builder: (context, state) => const MeetingFormScreen(),
      ),
      GoRoute(
        path: '/owner/meetings/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
          return MeetingDetailScreen(meetingId: id, isOwner: true);
        },
      ),
      GoRoute(
        path: '/partner/rewards',
        builder: (context, state) => const PartnerRewardsScreen(),
      ),
      GoRoute(
        path: '/partner/rewards/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
          return PartnerRewardGrantDetailScreen(grantId: id);
        },
      ),
      GoRoute(
        path: '/partner/meetings',
        builder: (context, state) => const MeetingsScreen(isOwner: false),
      ),
      GoRoute(
        path: '/partner/meetings/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
          return MeetingDetailScreen(meetingId: id, isOwner: false);
        },
      ),
      GoRoute(
        path: '/electrician/meetings',
        redirect: (context, state) => '/partner/meetings',
      ),
      GoRoute(
        path: '/partner/orders/create',
        builder: (context, state) {
          final extra = state.extra;
          return PartnerCreateOrderScreen(
            reorderFrom: extra is Map<String, dynamic> ? extra : null,
          );
        },
      ),
      GoRoute(
        path: '/electrician/rewards',
        redirect: (context, state) => '/partner/rewards',
      ),
      GoRoute(
        path: '/electrician/orders/create',
        redirect: (context, state) => '/partner/orders/create',
      ),
    ],
  );
}
