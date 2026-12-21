import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../models/address.dart';
import '../models/cart.dart';
import '../models/shop_with_partners.dart';
import '../services/api_service.dart';
import '../widgets/product_name_text.dart';
import '../widgets/eshop_price_text.dart';
import '../l10n/l10n.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final ApiService _api = ApiService();
  Cart? _cart;
  List<Address> _addresses = [];
  List<ShopWithPartners> _shopsWithPartnerSupport = [];
  Map<int, int?> _selectedPartners = {};
  double _grandTotal = 0;
  bool _loading = true;
  bool _placing = false;
  String? _error;
  int? _selectedAddressId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _api.getCheckout();
      final cartJson = data['cart'] as Map<String, dynamic>?;
      if (cartJson == null || (cartJson['items'] as List?)?.isEmpty == true) {
        setState(() {
          _loading = false;
          _cart = null;
        });
        return;
      }
      _cart = Cart.fromApiResponse(data);
      _addresses =
          (data['addresses'] as List<dynamic>?)
              ?.map((e) => Address.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      _shopsWithPartnerSupport = ShopWithPartners.fromJsonList(
        (data['shops_with_partner_support'] ??
                data['shops_with_electrician_support'])
            as List<dynamic>?,
      );
      _grandTotal = (data['grand_total'] as num?)?.toDouble() ?? 0;
      final defaultAddr = _addresses.where((a) => a.isDefault).toList();
      _selectedAddressId =
          (defaultAddr.isNotEmpty
                  ? defaultAddr.first
                  : _addresses.isNotEmpty
                  ? _addresses.first
                  : null)
              ?.id;
      setState(() => _loading = false);
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _placeOrder() async {
    if (_selectedAddressId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.pleaseSelectAddress)));
      return;
    }
    setState(() => _placing = true);
    try {
      final partnerMap = _selectedPartners.isNotEmpty
          ? _selectedPartners
          : null;
      await _api.placeOrder(_selectedAddressId!, electrician: partnerMap);
      if (mounted) {
        context.go('/orders');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.orderPlacedSuccessfully)),
        );
      }
    } catch (e) {
      setState(() => _placing = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _addNewAddress() async {
    final result = await Navigator.of(context).push<Address>(
      MaterialPageRoute(builder: (context) => _AddAddressScreen()),
    );
    if (result != null) {
      _addresses = await _api.getAddresses();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.checkout)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_cart == null || _cart!.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.checkout)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(context.l10n.yourCartIsEmpty),
              FilledButton(
                onPressed: () => context.go('/cart'),
                child: Text(context.l10n.viewCart),
              ),
            ],
          ),
        ),
      );
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.checkout)),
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
    final currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.checkout)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  context.l10n.shippingAddress,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (_addresses.isEmpty)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.add),
                    label: Text(context.l10n.addAddress),
                    onPressed: _addNewAddress,
                  )
                else
                  RadioGroup<int>(
                    groupValue: _selectedAddressId,
                    onChanged: (v) => setState(() => _selectedAddressId = v),
                    child: Column(
                      children: _addresses
                          .map(
                            (a) => RadioListTile<int>(
                              title: Text(a.name),
                              subtitle: Text(a.fullAddress),
                              value: a.id,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                if (_addresses.isNotEmpty)
                  TextButton.icon(
                    icon: const Icon(Icons.add),
                    label: Text(context.l10n.addNewAddress),
                    onPressed: _addNewAddress,
                  ),
                if (_shopsWithPartnerSupport.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    context.l10n.partnerOptional,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  ..._shopsWithPartnerSupport.map(
                    (shop) => _PartnerSelector(
                      shop: shop,
                      selectedId: _selectedPartners[shop.id],
                      onChanged: (id) => setState(() {
                        _selectedPartners = {..._selectedPartners, shop.id: id};
                      }),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  context.l10n.orderSummary,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ..._cart!.items.map(
                  (item) => ListTile(
                    leading: const Icon(Icons.shopping_bag_outlined),
                    title: ProductNameText(
                      item.product?.name ?? context.l10n.item,
                      hindi: item.product?.nameHi,
                    ),
                    trailing: Text(
                      item.priceVisibleOnEshop
                          ? currency.format(item.lineTotal)
                          : EshopPriceText.placeholder(context),
                    ),
                    subtitle: Text(
                      context.l10n.qtyLabel(item.quantity.toString()),
                    ),
                  ),
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.grandTotal,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      currency.format(_grandTotal),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(context.l10n.grandTotal),
                      Text(
                        currency.format(_grandTotal),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _placing || _addresses.isEmpty
                        ? null
                        : _placeOrder,
                    child: _placing
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(context.l10n.placeOrder),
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

class _PartnerSelector extends StatelessWidget {
  final ShopWithPartners shop;
  final int? selectedId;
  final ValueChanged<int?> onChanged;

  const _PartnerSelector({
    required this.shop,
    required this.selectedId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<int?>(
        initialValue: selectedId,
        decoration: InputDecoration(
          labelText: context.l10n.shopPartnerOptional(shop.name),
          border: const OutlineInputBorder(),
        ),
        items: [
          DropdownMenuItem<int?>(value: null, child: Text(context.l10n.none)),
          ...shop.partners.map(
            (e) =>
                DropdownMenuItem<int?>(value: e.id, child: Text(e.displayName)),
          ),
        ],
        onChanged: onChanged,
      ),
    );
  }
}

class _AddAddressScreen extends StatefulWidget {
  @override
  State<_AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<_AddAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final api = ApiService();
      await api.createAddress({
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'address_line1': _address.text.trim(),
      });
      if (mounted) {
        Navigator.of(context).pop(
          Address(
            id: 0,
            name: _name.text.trim(),
            phone: _phone.text.trim(),
            addressLine1: _address.text.trim(),
            city: '',
            state: '',
            country: '',
            postalCode: '',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.newAddress)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: InputDecoration(labelText: context.l10n.name),
              textCapitalization: TextCapitalization.words,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? context.l10n.required
                  : null,
            ),
            TextFormField(
              controller: _phone,
              decoration: InputDecoration(labelText: context.l10n.mobile),
              keyboardType: TextInputType.phone,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? context.l10n.required
                  : null,
            ),
            TextFormField(
              controller: _address,
              decoration: InputDecoration(labelText: context.l10n.address),
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? context.l10n.required
                  : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
