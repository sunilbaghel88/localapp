import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/shop.dart';
import '../services/api_service.dart';
import '../widgets/product_name_text.dart';
import '../widgets/voice_order_prompt.dart';
import '../l10n/l10n.dart';

/// Create an order on behalf of a customer — same flow as the partner web page
/// (shop, customer search, address, product lines with search, AI prompt).
class PartnerCreateOrderScreen extends StatefulWidget {
  final Map<String, dynamic>? reorderFrom;

  const PartnerCreateOrderScreen({super.key, this.reorderFrom});

  @override
  State<PartnerCreateOrderScreen> createState() =>
      _PartnerCreateOrderScreenState();
}

class _OrderLineEditor {
  _OrderLineEditor() {
    qtyController.text = '1';
  }

  factory _OrderLineEditor.fromAi(Map<String, dynamic> item) {
    final line = _OrderLineEditor();
    line.productId = aiInt(item['product_id']);
    final name = item['product_name'] as String? ?? '';
    final brand = item['brand'] as String?;
    line.productSearchController.text = brand != null && brand.isNotEmpty
        ? '$name ($brand)'
        : name;
    line.qtyController.text = '${item['quantity'] ?? 1}';
    final vars = (item['variants'] as List<dynamic>? ?? [])
        .map((e) => e as Map<String, dynamic>)
        .toList();
    line.variants = vars;
    line.selectedProduct = {
      'id': line.productId,
      'name': name,
      'name_hi': item['product_name_hi'],
      'variants': vars,
    };
    final vid = aiInt(item['variant_id']);
    if (vid != null) {
      line.variantId = vid;
    } else if (vars.length == 1) {
      line.variantId = aiInt(vars.first['id']);
    }
    return line;
  }

  factory _OrderLineEditor.fromReorder(
    Map<String, dynamic> item, {
    required String previousSizeLabel,
  }) {
    final line = _OrderLineEditor();
    line.productId = aiInt(item['product_id']);
    final name = (item['name'] ?? item['product_name'] ?? '').toString();
    final brand = item['brand'] as String?;
    line.productSearchController.text = brand != null && brand.isNotEmpty
        ? '$name ($brand)'
        : name;
    line.qtyController.text = '${item['quantity'] ?? 1}';
    final vars = (item['variants'] as List<dynamic>? ?? [])
        .whereType<Map>()
        .map((e) {
          final map = Map<String, dynamic>.from(e);
          map['id'] = aiInt(map['id']);
          return map;
        })
        .toList();
    final vid = aiInt(item['product_variant_id'] ?? item['variant_id']);
    if (vid != null && !vars.any((v) => aiInt(v['id']) == vid)) {
      vars.add({'id': vid, 'label': previousSizeLabel, 'price': 0, 'stock': 0});
    }
    line.variants = vars;
    line.selectedProduct = {
      'id': line.productId,
      'name': name,
      'name_hi': item['name_hi'] ?? item['product_name_hi'],
      'variants': vars,
    };
    if (vid != null) {
      line.variantId = vid;
    } else if (vars.length == 1) {
      line.variantId = aiInt(vars.first['id']);
    }
    return line;
  }

  int? productId;
  int? variantId;
  final TextEditingController productSearchController = TextEditingController();
  final TextEditingController qtyController = TextEditingController();
  List<Map<String, dynamic>> variants = [];
  List<Map<String, dynamic>> productSearchResults = [];
  Map<String, dynamic>? selectedProduct;

  void dispose() {
    productSearchController.dispose();
    qtyController.dispose();
  }

  bool get isEmptyRow {
    final q = qtyController.text.trim();
    return productId == null &&
        productSearchController.text.trim().isEmpty &&
        (q.isEmpty || q == '1') &&
        variantId == null;
  }
}

class _PartnerCreateOrderScreenState extends State<PartnerCreateOrderScreen> {
  final ApiService _api = ApiService();

  List<Shop> _shops = [];
  int? _shopId;

  final TextEditingController _customerSearchController =
      TextEditingController();
  int? _customerId;
  String? _customerLabel;
  List<Map<String, dynamic>> _customerResults = [];
  Timer? _customerDebounce;

  List<Map<String, dynamic>> _addresses = [];
  int? _addressId;

  final List<_OrderLineEditor> _lines = [];
  final TextEditingController _aiPromptController = TextEditingController();

  Timer? _productDebounce;
  int? _productSearchLineIndex;

  bool _loadingShops = true;
  bool _submitting = false;
  bool _aiBusy = false;
  bool _reordering = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _reordering = widget.reorderFrom != null;
    _lines.add(_OrderLineEditor());
    _loadShops();
  }

  Future<void> _loadShops() async {
    setState(() {
      _loadingShops = true;
      _error = null;
    });
    try {
      final shops = await _api.getPartnerShops();
      if (!mounted) return;
      final sid = shops.isNotEmpty ? shops.first.id : null;
      setState(() {
        _shops = shops;
        _shopId = sid;
        _loadingShops = false;
      });
      await _applyReorderIfAny();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loadingShops = false;
      });
    }
  }

  @override
  void dispose() {
    _customerDebounce?.cancel();
    _productDebounce?.cancel();
    _customerSearchController.dispose();
    _aiPromptController.dispose();
    for (final l in _lines) {
      l.dispose();
    }
    super.dispose();
  }

  Future<void> _applyReorderIfAny() async {
    final draft = widget.reorderFrom;
    if (draft == null) return;

    final shopId = aiInt(draft['shop_id']);
    if (shopId != null && _shops.any((s) => s.id == shopId)) {
      _shopId = shopId;
    }

    final rawItems = (draft['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    for (final line in _lines) {
      line.dispose();
    }
    _lines
      ..clear()
      ..addAll(
        rawItems.isEmpty
            ? [_OrderLineEditor()]
            : rawItems.map(
                (item) => _OrderLineEditor.fromReorder(
                  item,
                  previousSizeLabel: context.l10n.previousSize,
                ),
              ),
      );

    final customer = draft['customer'];
    if (customer is Map) {
      final id = aiInt(customer['id']);
      final name = (customer['name'] ?? '').toString().trim();
      if (id != null) {
        await _selectCustomer({
          'id': id,
          'name': name,
          'label': name.isEmpty ? context.l10n.customer : name,
        });
        final addressId = aiInt(draft['address_id']);
        if (addressId != null &&
            _addresses.any((a) => aiInt(a['id']) == addressId)) {
          _addressId = addressId;
        }
      }
    }

    if (mounted) setState(() {});
  }

  void _onCustomerQueryChanged(String q) {
    _customerDebounce?.cancel();
    final trimmed = q.trim();
    if (trimmed.length < 2) {
      setState(() => _customerResults = []);
      return;
    }
    _customerDebounce = Timer(const Duration(milliseconds: 300), () async {
      try {
        final rows = await _api.searchPartnerOrderCustomers(trimmed);
        if (!mounted) return;
        setState(() => _customerResults = rows);
      } catch (_) {
        if (!mounted) return;
        setState(() => _customerResults = []);
      }
    });
  }

  Future<void> _selectCustomer(Map<String, dynamic> row) async {
    final id = aiInt(row['id']);
    if (id == null) return;
    setState(() {
      _customerId = id;
      _customerLabel = row['label'] as String? ?? '${row['name']}';
      _customerSearchController.text = _customerLabel ?? '';
      _customerResults = [];
      _addressId = null;
      _addresses = [];
    });
    try {
      final addrs = await _api.getPartnerOrderCustomerAddresses(id);
      if (!mounted) return;
      setState(() {
        _addresses = addrs;
        if (addrs.isNotEmpty) {
          _addressId = aiInt(addrs.first['id']);
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _addresses = []);
    }
  }

  void _onProductQueryChanged(int lineIndex, String q) {
    _productDebounce?.cancel();
    final shopId = _shopId;
    if (shopId == null) return;

    final line = _lines[lineIndex];
    line.productId = null;
    line.variantId = null;
    line.variants = [];
    line.selectedProduct = null;
    line.productSearchResults = [];

    final trimmed = q.trim();
    if (trimmed.length < 2) {
      setState(() {});
      return;
    }

    _productSearchLineIndex = lineIndex;
    _productDebounce = Timer(const Duration(milliseconds: 300), () async {
      try {
        final products = await _api.searchPartnerOrderProducts(shopId, trimmed);
        if (!mounted || _productSearchLineIndex != lineIndex) return;
        setState(() {
          _lines[lineIndex].productSearchResults = products;
        });
      } catch (_) {
        if (!mounted || _productSearchLineIndex != lineIndex) return;
        setState(() {
          _lines[lineIndex].productSearchResults = [];
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.couldNotSearchProducts)),
          );
        }
      }
    });
  }

  void _applyProductToLine(int lineIndex, Map<String, dynamic> p) {
    final line = _lines[lineIndex];
    final id = p['id'] as int;
    final rawVariants = (p['variants'] as List<dynamic>? ?? [])
        .map((e) => e as Map<String, dynamic>)
        .toList();

    line.productId = id;
    line.selectedProduct = p;
    line.variants = rawVariants;
    line.productSearchResults = [];
    line.productSearchController.text = p['name'] as String? ?? '';

    if (rawVariants.length == 1) {
      line.variantId = rawVariants.first['id'] as int;
    } else {
      line.variantId = null;
    }
    setState(() {});
  }

  void _addLine() {
    if (_shopId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.selectShopFirst)));
      return;
    }
    setState(() => _lines.add(_OrderLineEditor()));
  }

  void _removeLine(int i) {
    if (_lines.length <= 1) {
      setState(() {
        _lines[0].productId = null;
        _lines[0].variantId = null;
        _lines[0].variants = [];
        _lines[0].selectedProduct = null;
        _lines[0].productSearchController.clear();
        _lines[0].qtyController.text = '1';
      });
      return;
    }
    setState(() {
      _lines[i].dispose();
      _lines.removeAt(i);
    });
  }

  void _removeEmptyLinesForAi() {
    final kept = <_OrderLineEditor>[];
    for (final l in _lines) {
      if (!l.isEmptyRow) {
        kept.add(l);
      } else {
        l.dispose();
      }
    }
    _lines.clear();
    _lines.addAll(kept);
  }

  Future<void> _applyAi() async {
    final shopId = _shopId;
    final prompt = _aiPromptController.text.trim();
    if (shopId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.selectShopFirst)));
      return;
    }
    if (prompt.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.typeWhatYouWant)));
      return;
    }

    setState(() => _aiBusy = true);
    try {
      final json = await _api.partnerOrderAiSuggest(shopId, prompt);
      final items = (json['data'] as List<dynamic>? ?? [])
          .map((e) => e as Map<String, dynamic>)
          .toList();
      final missing = (json['missing'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList();

      if (!mounted) return;
      final resolved = await resolveAiSuggestItems(context, items);
      if (!mounted) return;
      if (resolved.isNotEmpty) {
        _removeEmptyLinesForAi();
        final newLines = resolved.map(_OrderLineEditor.fromAi).toList();
        setState(() {
          _lines.addAll(newLines);
        });
      }

      var msg = resolved.isEmpty
          ? context.l10n.noProductsMatchedRequest
          : context.l10n.addedItemsCount(resolved.length);
      if (missing.isNotEmpty) {
        msg += context.l10n.notFoundList(missing.join(', '));
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } on DioException catch (e) {
      final data = e.response?.data;
      String msg = context.l10n.couldNotProcessAi;
      if (data is Map) {
        final errs = data['errors'];
        if (errs is Map &&
            errs['prompt'] is List &&
            (errs['prompt'] as List).isNotEmpty) {
          msg = '${(errs['prompt'] as List).first}';
        } else if (data['message'] != null) {
          msg = data['message'].toString();
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.aiRequestFailed(e.toString()))),
      );
    } finally {
      if (mounted) setState(() => _aiBusy = false);
    }
  }

  Future<void> _submit() async {
    final shopId = _shopId;
    final customerId = _customerId;
    if (shopId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.selectShop)));
      return;
    }
    if (customerId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.selectCustomer)));
      return;
    }

    final payloadItems = <Map<String, dynamic>>[];
    for (final line in _lines) {
      final pid = line.productId;
      final vid = line.variantId;
      final qty = int.tryParse(line.qtyController.text.trim()) ?? 0;
      if (pid == null && line.isEmptyRow) continue;
      if (pid == null || vid == null || qty < 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.eachLineNeedsProduct)),
        );
        return;
      }
      payloadItems.add({
        'product_id': pid,
        'product_variant_id': vid,
        'quantity': qty,
      });
    }

    if (payloadItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.addAtLeastOneProductLine)),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final order = await _api.createPartnerOrderOnBehalf(
        shopId: shopId,
        customerUserId: customerId,
        addressId: _addressId,
        items: payloadItems,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.orderCreated(order.id.toString()))),
      );
      context.go('/home');
    } on DioException catch (e) {
      final data = e.response?.data;
      if (!mounted) return;
      if (data is Map && data['errors'] != null) {
        final errs = data['errors'];
        if (errs is Map) {
          final first = errs.values
              .expand((v) => v is List ? v : [v])
              .cast<String?>()
              .firstWhere(
                (x) => x != null && x.isNotEmpty,
                orElse: () => e.message,
              );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(first ?? context.l10n.saveFailed)),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.saveFailedError(e.message ?? '')),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.saveFailedError(e.toString()))),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.saveFailedError(e.toString()))),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingShops) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_shops.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.createOrderTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _error ?? context.l10n.youHaveNoShops,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _reordering ? context.l10n.reorder : context.l10n.createOrderTitle,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_reordering)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  context.l10n.loadedFromPreviousOrder,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            DropdownButtonFormField<int>(
              // ignore: deprecated_member_use
              value: _shopId,
              decoration: InputDecoration(labelText: context.l10n.shopRequired),
              items: _shops
                  .map(
                    (s) => DropdownMenuItem(value: s.id, child: Text(s.name)),
                  )
                  .toList(),
              onChanged: (v) {
                setState(() {
                  _shopId = v;
                  for (final l in _lines) {
                    l.productId = null;
                    l.variantId = null;
                    l.variants = [];
                    l.selectedProduct = null;
                    l.productSearchResults = [];
                    l.productSearchController.clear();
                  }
                });
              },
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.customerRequired,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _customerSearchController,
              decoration: InputDecoration(
                hintText: context.l10n.nameEmailOrPhone,
                border: OutlineInputBorder(),
              ),
              onChanged: _onCustomerQueryChanged,
            ),
            if (_customerId != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  context.l10n.selectedLabel(_customerLabel ?? ''),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            if (_customerResults.isNotEmpty)
              Card(
                margin: const EdgeInsets.only(top: 8),
                child: Column(
                  children: _customerResults.map((row) {
                    return ListTile(
                      title: Text(row['label'] as String? ?? ''),
                      onTap: () => _selectCustomer(row),
                    );
                  }).toList(),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              context.l10n.shippingAddress,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            if (_customerId == null)
              Text(
                context.l10n.selectCustomerFirst,
                style: TextStyle(color: Theme.of(context).colorScheme.outline),
              )
            else if (_addresses.isEmpty)
              Text(
                context.l10n.noAddressOptional,
                style: TextStyle(color: Theme.of(context).colorScheme.outline),
              )
            else
              DropdownButtonFormField<int?>(
                // ignore: deprecated_member_use
                value: _addressId,
                decoration: InputDecoration(border: OutlineInputBorder()),
                items: [
                  DropdownMenuItem<int?>(
                    value: null,
                    child: Text(context.l10n.noAddressOptional),
                  ),
                  ..._addresses.map((a) {
                    final id = a['id'] as int;
                    final label = a['label'] as String? ?? '';
                    final line = a['line'] as String? ?? '';
                    return DropdownMenuItem<int?>(
                      value: id,
                      child: Text(label.isEmpty ? line : '$label — $line'),
                    );
                  }),
                ],
                onChanged: (v) => setState(() => _addressId = v),
              ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.products,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton.icon(
                  onPressed: _addLine,
                  icon: const Icon(Icons.add),
                  label: Text(context.l10n.addLine),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.searchAndAddAi,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              context.l10n.typeOrSpeakExample,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 8),
            VoiceOrderPrompt(
              controller: _aiPromptController,
              enabled: !_aiBusy,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _aiBusy ? null : _applyAi,
              icon: _aiBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(
                _aiBusy ? context.l10n.searching : context.l10n.searchAndAdd,
              ),
            ),
            const SizedBox(height: 20),
            ...List.generate(_lines.length, (i) {
              final line = _lines[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.l10n.lineNumber(i + 1),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          IconButton(
                            onPressed: () => _removeLine(i),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                      TextField(
                        controller: line.productSearchController,
                        decoration: InputDecoration(
                          labelText: context.l10n.searchProductHint,
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (v) => _onProductQueryChanged(i, v),
                      ),
                      if ((line.selectedProduct?['name'] as String? ?? '')
                          .trim()
                          .isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: ProductNameText(
                            line.selectedProduct!['name'] as String,
                            hindi: line.selectedProduct?['name_hi'] as String?,
                            showEnglish: false,
                          ),
                        ),
                      if (line.productSearchResults.isNotEmpty)
                        Card(
                          margin: const EdgeInsets.only(top: 8),
                          child: Column(
                            children: line.productSearchResults.map((p) {
                              final brand = p['brand'] as String?;
                              return ListTile(
                                title: ProductNameText(
                                  p['name'] as String? ?? '',
                                  hindi: p['name_hi'] as String?,
                                ),
                                subtitle: brand != null && brand.isNotEmpty
                                    ? Text(brand)
                                    : null,
                                onTap: () => _applyProductToLine(i, p),
                              );
                            }).toList(),
                          ),
                        ),
                      if (line.variants.length > 1) ...[
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int?>(
                          // ignore: deprecated_member_use
                          value: line.variantId,
                          decoration: InputDecoration(
                            labelText: context.l10n.variantRequired,
                          ),
                          items: [
                            DropdownMenuItem<int?>(
                              value: null,
                              child: Text(context.l10n.chooseVariant),
                            ),
                            ...line.variants.map(
                              (v) => DropdownMenuItem<int?>(
                                value: v['id'] as int,
                                child: Text(
                                  context.l10n.variantPriceStock(
                                    v['label'].toString(),
                                    v['price'].toString(),
                                    v['stock'].toString(),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          onChanged: (v) => setState(() => line.variantId = v),
                        ),
                      ] else if (line.variants.length == 1)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            context.l10n.variantColonPrice(
                              line.variants.first['label'].toString(),
                              line.variants.first['price'].toString(),
                            ),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: line.qtyController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: context.l10n.qtyRequired,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            Text(
              context.l10n.productsLimitedToShop,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      _reordering
                          ? context.l10n.placeOrderLower
                          : context.l10n.createOrderTitle,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
