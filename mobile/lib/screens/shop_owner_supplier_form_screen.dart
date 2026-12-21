import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/shop.dart';
import '../models/shop_supplier.dart';
import '../services/api_service.dart';
import '../l10n/l10n.dart';

class ShopOwnerSupplierFormScreen extends StatefulWidget {
  final int? supplierId;
  final int? shopId;

  const ShopOwnerSupplierFormScreen({
    super.key,
    required this.supplierId,
    this.shopId,
  });

  @override
  State<ShopOwnerSupplierFormScreen> createState() =>
      _ShopOwnerSupplierFormScreenState();
}

class _ShopOwnerSupplierFormScreenState
    extends State<ShopOwnerSupplierFormScreen> {
  final ApiService _api = ApiService();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _gstinController = TextEditingController();
  final _marginController = TextEditingController(text: '0');

  List<Shop> _shops = [];
  int? _shopId;
  ShopSupplier? _supplier;
  bool _loading = true;
  bool _saving = false;
  bool _applying = false;
  String? _error;

  bool get _isCreate => widget.supplierId == null;

  @override
  void initState() {
    super.initState();
    _shopId = widget.shopId;
    _init();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _gstinController.dispose();
    _marginController.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final shops = await _api.getMyShops();
      ShopSupplier? supplier;
      if (widget.supplierId != null) {
        supplier = await _api.getShopSupplier(widget.supplierId!);
      }
      if (!mounted) return;
      setState(() {
        _shops = shops;
        _supplier = supplier;
        if (supplier != null) {
          _shopId = supplier.shopId;
          _nameController.text = supplier.name;
          _gstinController.text = supplier.gstin ?? '';
          _marginController.text = _formatMargin(supplier.defaultMarginPercent);
        } else {
          _shopId ??= shops.isNotEmpty ? shops.first.id : null;
        }
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  static String _formatMargin(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toStringAsFixed(2);
  }

  double get _margin {
    return double.tryParse(_marginController.text.trim()) ?? 0;
  }

  Future<void> _save({bool applyAfter = false}) async {
    if (!_formKey.currentState!.validate()) return;
    final shopId = _shopId;
    if (shopId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.selectShopFirst)));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final payload = <String, dynamic>{
        'name': _nameController.text.trim(),
        'gstin': _gstinController.text.trim().isEmpty
            ? null
            : _gstinController.text.trim(),
        'default_margin_percent': _margin,
      };
      late ShopSupplier saved;
      if (_isCreate) {
        saved = await _api.createShopSupplier({...payload, 'shop_id': shopId});
      } else {
        saved = await _api.updateShopSupplier(widget.supplierId!, payload);
      }
      if (!mounted) return;
      setState(() {
        _supplier = saved;
        _saving = false;
      });
      if (applyAfter && !_isCreate) {
        await _applyMargin();
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isCreate
                ? context.l10n.supplierSaved
                : context.l10n.supplierMarginSaved,
          ),
        ),
      );
      if (_isCreate) {
        context.go('/owner/suppliers/${saved.id}');
      }
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _apiError(e);
        _saving = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _saving = false;
      });
    }
  }

  Future<void> _confirmApply() async {
    if (!_formKey.currentState!.validate()) return;
    final count = _supplier?.productsCount ?? 0;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.applyMarginToAllQ),
        content: Text(
          count == 0
              ? context.l10n.supplierHasNoProducts(_formatMargin(_margin))
              : context.l10n.setAllSupplierProducts(
                  count,
                  count == 1 ? '' : 's',
                  _formatMargin(_margin),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              count == 0 ? context.l10n.saveDefault : context.l10n.applyToAll,
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    if (count == 0) {
      await _save();
      return;
    }
    await _save(applyAfter: true);
  }

  Future<void> _applyMargin() async {
    final id = widget.supplierId ?? _supplier?.id;
    if (id == null) return;
    setState(() => _applying = true);
    try {
      final result = await _api.applyShopSupplierMargin(
        supplierId: id,
        marginPercent: _margin,
      );
      if (!mounted) return;
      final products = result['products_updated'] as num? ?? 0;
      final variants = result['variants_updated'] as num? ?? 0;
      final supplier = result['supplier'];
      setState(() {
        if (supplier is Map<String, dynamic>) {
          _supplier = ShopSupplier.fromJson(supplier);
        }
        _applying = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.updatedSellingPrices(
              products.toInt(),
              products == 1 ? '' : 's',
              variants.toInt(),
              variants == 1 ? '' : 's',
            ),
          ),
        ),
      );
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _apiError(e);
        _applying = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _applying = false;
      });
    }
  }

  String _apiError(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['errors'] is Map) {
      final errs = data['errors'] as Map;
      for (final v in errs.values) {
        if (v is List && v.isNotEmpty) return v.first.toString();
        if (v != null) return v.toString();
      }
    }
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    return e.message ?? context.l10n.requestFailed;
  }

  @override
  Widget build(BuildContext context) {
    final busy = _saving || _applying;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isCreate ? context.l10n.addSupplier : context.l10n.supplierMargin,
        ),
        actions: [
          if (!_loading)
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: busy ? null : () => _save(),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_error != null) ...[
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 16),
                ],
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_isCreate && _shops.length > 1) ...[
                        DropdownButtonFormField<int>(
                          // ignore: deprecated_member_use
                          value: _shopId,
                          decoration: InputDecoration(
                            labelText: context.l10n.shop,
                            border: OutlineInputBorder(),
                          ),
                          items: _shops
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s.id,
                                  child: Text(s.name),
                                ),
                              )
                              .toList(),
                          onChanged: busy
                              ? null
                              : (v) => setState(() => _shopId = v),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: context.l10n.supplierName,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v ?? '').trim().isEmpty
                            ? context.l10n.nameIsRequired
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _gstinController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          labelText: context.l10n.gstinOptional,
                          helperText: context.l10n.usedToMatchSupplier,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _marginController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: context.l10n.defaultMarginPercent,
                          helperText: context.l10n.savedForSupplierHelp,
                          border: OutlineInputBorder(),
                          suffixText: '%',
                        ),
                        validator: (v) {
                          final n = double.tryParse((v ?? '').trim());
                          if (n == null || n < 0) {
                            return context.l10n.enterMarginZeroOrMore;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: busy ? null : () => _save(),
                        child: _saving && !_applying
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                _isCreate
                                    ? context.l10n.saveSupplier
                                    : context.l10n.saveDefault,
                              ),
                      ),
                      if (!_isCreate) ...[
                        const SizedBox(height: 12),
                        FilledButton.tonal(
                          onPressed: busy ? null : _confirmApply,
                          child: _applying
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  context.l10n.applyMarginAllProducts(
                                    _formatMargin(_margin),
                                    _supplier?.productsCount ?? 0,
                                  ),
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
