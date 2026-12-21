import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../models/cart.dart';
import '../models/cart_item.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/product_name_text.dart';
import '../widgets/eshop_price_text.dart';
import '../l10n/l10n.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final ApiService _api = ApiService();
  Cart? _cart;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!context.read<AuthProvider>().isAuthenticated) {
      setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _api.getCart();
      setState(() {
        _cart = Cart.fromApiResponse(data);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _updateQuantity(CartItem item, int quantity) async {
    try {
      final data = await _api.updateCartItem(item.id, quantity);
      setState(() => _cart = Cart.fromApiResponse(data));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _remove(CartItem item) async {
    try {
      final data = await _api.removeCartItem(item.id);
      setState(() => _cart = Cart.fromApiResponse(data));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!context.watch<AuthProvider>().isAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.cart)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(context.l10n.pleaseLoginCart),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.push('/login'),
                child: Text(context.l10n.login),
              ),
            ],
          ),
        ),
      );
    }
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.cart)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.cart)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_error!),
              FilledButton(onPressed: _load, child: Text(context.l10n.retry)),
            ],
          ),
        ),
      );
    }
    final cart = _cart;
    if (cart == null || cart.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.cart)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(context.l10n.yourCartIsEmpty),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/products'),
                child: Text(context.l10n.browseProducts),
              ),
            ],
          ),
        ),
      );
    }
    final currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.cart)),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: cart.items.length,
              itemBuilder: (context, i) {
                final item = cart.items[i];
                final product = item.product;
                final variant = item.variant;
                final imageUrl = product?.primaryImage?.fullUrl;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (imageUrl != null)
                          CachedNetworkImage(
                            imageUrl: imageUrl,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          )
                        else
                          const SizedBox(
                            width: 80,
                            height: 80,
                            child: Icon(Icons.image),
                          ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ProductNameText(
                                product?.name ?? context.l10n.product,
                                hindi: product?.nameHi,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (variant?.name != null)
                                Text(
                                  variant!.name!,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              EshopPriceText(
                                visible: item.priceVisibleOnEshop,
                                price: currency.format(item.price),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                    ),
                                    onPressed: item.quantity > 1
                                        ? () => _updateQuantity(
                                            item,
                                            item.quantity - 1,
                                          )
                                        : null,
                                  ),
                                  Text('${item.quantity}'),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed:
                                        variant != null &&
                                            item.quantity < variant.stock
                                        ? () => _updateQuantity(
                                            item,
                                            item.quantity + 1,
                                          )
                                        : null,
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => _remove(item),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(context.l10n.subtotal),
                      Text(
                        cart.allEshopPricesVisible
                            ? currency.format(cart.subtotal)
                            : EshopPriceText.placeholder(context),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => context.push('/checkout'),
                      child: Text(context.l10n.proceedToCheckout),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
