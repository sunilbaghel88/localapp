import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../core/api_client.dart';
import '../models/brand.dart';
import '../models/category.dart';
import '../models/product_image.dart';
import '../models/product_variant.dart';
import '../models/shop.dart';
import '../models/shop_supplier.dart';
import '../services/api_service.dart';
import '../l10n/l10n.dart';

class ShopOwnerProductFormScreen extends StatefulWidget {
  final int? productId;

  const ShopOwnerProductFormScreen({super.key, required this.productId});

  @override
  State<ShopOwnerProductFormScreen> createState() =>
      _ShopOwnerProductFormScreenState();
}

class _ShopOwnerProductFormScreenState
    extends State<ShopOwnerProductFormScreen> {
  final ApiService _api = ApiService();

  final _nameController = TextEditingController();
  final _hindiNameController = TextEditingController();
  final _hsnController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _brandNameController = TextEditingController();
  final _marginController = TextEditingController(text: '0');

  bool _loading = true;
  bool _saving = false;
  bool _hindiBusy = false;
  bool _imageBusy = false;
  String? _error;

  List<Shop> _shops = [];
  List<Category> _categories = [];
  List<Brand> _brands = [];
  List<ShopSupplier> _suppliers = [];

  int? _selectedShopId;
  int? _selectedParentCategoryId;
  int? _selectedCategoryId;
  int? _selectedBrandId;
  int? _selectedSupplierId;
  String _status = 'draft';
  bool _priceVisibleOnEshop = false;

  List<Category> get _subcategories {
    final parentId = _selectedParentCategoryId;
    if (parentId == null) return const [];
    final parent = _categories.where((c) => c.id == parentId).firstOrNull;
    return parent?.children ?? const [];
  }

  final List<_VariantRow> _variants = [];
  final List<_ImageRow> _images = [];

  @override
  void initState() {
    super.initState();
    _init();
  }

  void _resetVariants() {
    for (final v in _variants) {
      v.dispose();
    }
    _variants.clear();
  }

  void _resetImages() {
    for (final img in _images) {
      img.dispose();
    }
    _images.clear();
  }

  Future<void> _init() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _resetVariants();
      _resetImages();

      final shops = await _api.getMyShops();
      final categories = await _api.getShopCategories();
      final brands = await _api.getShopBrands();

      if (!mounted) return;
      setState(() {
        _shops = shops;
        _categories = categories;
        _brands = brands;

        _selectedShopId = shops.isNotEmpty ? shops.first.id : null;
        _selectedParentCategoryId = categories.isNotEmpty
            ? categories.first.id
            : null;
        _selectedCategoryId =
            categories.isNotEmpty && categories.first.children.isNotEmpty
            ? categories.first.children.first.id
            : null;
        _loading = false;
      });

      if (widget.productId != null) {
        await _loadProduct(widget.productId!);
      } else {
        _variants.add(_VariantRow.empty());
        if (_selectedShopId != null) {
          await _loadSuppliers(_selectedShopId);
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadProduct(int id) async {
    final p = await _api.getShopProduct(id);
    if (!mounted) return;

    setState(() {
      _nameController.text = p.name;
      _hindiNameController.text = p.nameHi ?? '';
      _hsnController.text = p.hsnCode ?? '';
      _descriptionController.text = p.description ?? '';
      _status = p.status;
      _priceVisibleOnEshop = p.priceVisibleOnEshop;
      _selectedShopId = p.shopId ?? _selectedShopId;
      _selectedCategoryId = p.categoryId;
      _selectedBrandId = p.brandId;
      _selectedSupplierId = p.supplierId;
      _marginController.text = _formatMargin(p.marginPercent);

      if (p.brandId == null && (p.brand ?? '').trim().isNotEmpty) {
        _brandNameController.text = p.brand!;
      }

      if (_categories.isNotEmpty && p.categoryId != null) {
        final parent = _categories
            .where((parent) => parent.children.any((c) => c.id == p.categoryId))
            .firstOrNull;
        _selectedParentCategoryId = parent?.id;
      }

      _resetVariants();
      _resetImages();

      for (final v in p.variants) {
        _variants.add(_VariantRow.fromVariant(v));
      }
      if (_variants.isEmpty) _variants.add(_VariantRow.empty());

      for (final img in p.images) {
        _images.add(_ImageRow.fromImage(img));
      }
      _loading = false;
    });
    await _loadSuppliers(_selectedShopId);
  }

  Future<void> _loadSuppliers(int? shopId) async {
    if (shopId == null) {
      if (!mounted) return;
      setState(() => _suppliers = []);
      return;
    }
    try {
      final list = await _api.getShopSuppliers(shopId: shopId);
      if (!mounted) return;
      setState(() {
        _suppliers = list;
        if (_selectedSupplierId != null &&
            !list.any((s) => s.id == _selectedSupplierId)) {
          _selectedSupplierId = null;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _suppliers = []);
    }
  }

  static String _formatMargin(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toStringAsFixed(2);
  }

  static double _sellingFrom(double cost, double margin) {
    final raw = cost * (1 + margin / 100);
    if (!raw.isFinite || raw < 0) return 0;
    final twoDp = double.parse(raw.toStringAsFixed(2));
    return twoDp.roundToDouble();
  }

  void _applyMarginToPrices() {
    final margin = double.tryParse(_marginController.text.trim()) ?? 0;
    setState(() {
      for (final v in _variants) {
        final cost = double.tryParse(v.costPriceController.text.trim()) ?? 0;
        if (cost > 0) {
          v.priceController.text = _sellingFrom(
            cost,
            margin,
          ).toStringAsFixed(0);
        }
      }
    });
  }

  void _useSupplierDefault() {
    final id = _selectedSupplierId;
    if (id == null) return;
    final supplier = _suppliers.where((s) => s.id == id).firstOrNull;
    if (supplier == null) return;
    setState(() {
      _marginController.text = _formatMargin(supplier.defaultMarginPercent);
    });
  }

  Future<void> _addSupplier() async {
    final shopId = _selectedShopId;
    if (shopId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.selectShopFirst)));
      return;
    }
    final nameController = TextEditingController();
    final gstinController = TextEditingController();
    final marginController = TextEditingController(
      text: _marginController.text,
    );
    final created = await showDialog<ShopSupplier>(
      context: context,
      builder: (context) {
        String? error;
        bool saving = false;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(context.l10n.addSupplier),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  TextField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(labelText: context.l10n.name),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: gstinController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      labelText: context.l10n.gstinOptional,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: marginController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: context.l10n.defaultMarginPercent,
                      suffixText: '%',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.of(context).pop(),
                  child: Text(context.l10n.cancel),
                ),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          final name = nameController.text.trim();
                          if (name.isEmpty) {
                            setDialogState(
                              () => error = context.l10n.nameIsRequired,
                            );
                            return;
                          }
                          setDialogState(() {
                            saving = true;
                            error = null;
                          });
                          try {
                            final supplier = await _api.createShopSupplier({
                              'shop_id': shopId,
                              'name': name,
                              'gstin': gstinController.text.trim().isEmpty
                                  ? null
                                  : gstinController.text.trim(),
                              'default_margin_percent':
                                  double.tryParse(
                                    marginController.text.trim(),
                                  ) ??
                                  0,
                            });
                            if (context.mounted) {
                              Navigator.of(context).pop(supplier);
                            }
                          } catch (e) {
                            setDialogState(() {
                              saving = false;
                              error = e.toString();
                            });
                          }
                        },
                  child: saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(context.l10n.save),
                ),
              ],
            );
          },
        );
      },
    );
    nameController.dispose();
    gstinController.dispose();
    marginController.dispose();
    if (created == null || !mounted) return;
    setState(() {
      _suppliers = [..._suppliers, created];
      _selectedSupplierId = created.id;
      _marginController.text = _formatMargin(created.defaultMarginPercent);
    });
  }

  Future<void> _fillHindiName() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.enterProductNameFirst)),
      );
      return;
    }
    setState(() => _hindiBusy = true);
    try {
      final hindi = await _api.suggestProductHindiName(name);
      if (!mounted) return;
      setState(() => _hindiNameController.text = hindi);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.couldNotGetHindiName)),
      );
    } finally {
      if (mounted) setState(() => _hindiBusy = false);
    }
  }

  String? get _brandLabel {
    if (_selectedBrandId != null) {
      return _brands.where((b) => b.id == _selectedBrandId).firstOrNull?.name;
    }
    final typed = _brandNameController.text.trim();
    return typed.isEmpty ? null : typed;
  }

  Future<void> _generateImage() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.enterProductNameFirst)),
      );
      return;
    }
    if (_imageBusy) return;

    setState(() => _imageBusy = true);
    try {
      final url = await _api.generateShopProductImage(
        name: name,
        brand: _brandLabel,
      );
      if (!mounted) return;

      _ImageRow? empty;
      for (final img in _images) {
        if (!img.hasServerUrl &&
            img.localPreviewBytes == null &&
            !img.uploading) {
          empty = img;
          break;
        }
      }
      final hasPrimary = _images.any(
        (img) => img.isPrimary && img.hasServerUrl,
      );

      setState(() {
        if (empty != null) {
          empty.serverUrl = url;
          if (!hasPrimary) empty.isPrimary = true;
        } else {
          var nextSort = 0;
          for (final img in _images) {
            final sort = int.tryParse(img.sortOrderController.text.trim()) ?? 0;
            if (sort >= nextSort) nextSort = sort + 1;
          }
          _images.add(
            _ImageRow(
              serverUrl: url,
              sortOrderController: TextEditingController(text: '$nextSort'),
              isPrimary: !hasPrimary,
            ),
          );
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_generateImageError(e))));
    } finally {
      if (mounted) setState(() => _imageBusy = false);
    }
  }

  String _generateImageError(Object e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map) {
        final errors = data['errors'];
        if (errors is Map &&
            errors['name'] is List &&
            (errors['name'] as List).isNotEmpty) {
          return (errors['name'] as List).first.toString();
        }
        final message = data['message'];
        if (message is String && message.trim().isNotEmpty) {
          return message;
        }
      }
    }
    return context.l10n.couldNotGenerateImage;
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final desc = _descriptionController.text.trim();
    final brandName = _brandNameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.productNameRequired)));
      return;
    }
    if (_selectedShopId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.shopIsRequired)));
      return;
    }
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.categoryRequired)));
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      if (_variants.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.addAtLeastOneVariant)),
        );
        return;
      }

      final variants = _variants.map((v) => v.toPayload()).toList();
      for (final v in _variants) {
        if (v.skuText.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.variantSkuRequired)),
          );
          return;
        }
      }

      for (final img in _images) {
        if (!img.hasServerUrl) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.uploadImageEachRow)),
          );
          return;
        }
      }

      final images = _images.map((img) => img.toPayload()).toList();

      final payload = <String, dynamic>{
        'shop_id': _selectedShopId,
        'name': name,
        'name_hi': _hindiNameController.text.trim().isEmpty
            ? null
            : _hindiNameController.text.trim(),
        'hsn_code': _hsnController.text.trim().isEmpty
            ? null
            : _hsnController.text.trim(),
        'status': _status,
        'price_visible_on_eshop': _priceVisibleOnEshop,
        'category_id': _selectedCategoryId,
        'description': desc.isEmpty ? null : desc,
        'variants': variants,
        'images': images,
      };

      payload['supplier_id'] = _selectedSupplierId;
      payload['margin_percent'] =
          double.tryParse(_marginController.text.trim()) ?? 0;

      if (_selectedBrandId != null) {
        payload['brand_id'] = _selectedBrandId;
      } else if (brandName.isNotEmpty) {
        payload['brand_name'] = brandName;
      }

      final saved = widget.productId == null
          ? await _api.createShopProduct(payload)
          : await _api.updateShopProduct(widget.productId!, payload);

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.productSaved)));
      context.go('/owner/products/${saved.id}');
    } catch (e) {
      setState(() => _error = e.toString());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.saveFailedError(e.toString()))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hindiNameController.dispose();
    _hsnController.dispose();
    _descriptionController.dispose();
    _brandNameController.dispose();
    _marginController.dispose();
    for (final v in _variants) {
      v.dispose();
    }
    for (final img in _images) {
      img.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSave = !_saving && !_loading;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.productId == null
              ? context.l10n.createProduct
              : context.l10n.editProductTitle,
        ),
        actions: [
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: canSave ? _submit : null,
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

                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: context.l10n.productName,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _hindiNameController,
                  decoration: InputDecoration(
                    labelText: context.l10n.hindiName,
                    helperText: context.l10n.savedWithProductShown,
                    suffixIcon: _hindiBusy
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : IconButton(
                            tooltip: context.l10n.getHindiName,
                            onPressed: _fillHindiName,
                            icon: const Icon(Icons.auto_awesome),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _hsnController,
                  decoration: InputDecoration(
                    labelText: context.l10n.hsnCode,
                    helperText: context.l10n.usedOnSalesInvoices,
                  ),
                ),
                const SizedBox(height: 12),

                DropdownMenu<int>(
                  label: Text(context.l10n.shop),
                  initialSelection: _selectedShopId,
                  onSelected: (v) {
                    setState(() {
                      _selectedShopId = v;
                      _selectedSupplierId = null;
                    });
                    _loadSuppliers(v);
                  },
                  dropdownMenuEntries: _shops
                      .map(
                        (s) =>
                            DropdownMenuEntry<int>(value: s.id, label: s.name),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),

                DropdownMenu<String>(
                  label: Text(context.l10n.status),
                  initialSelection: _status,
                  onSelected: (v) => setState(() => _status = v ?? _status),
                  dropdownMenuEntries: [
                    DropdownMenuEntry(
                      value: 'draft',
                      label: context.l10n.draft,
                    ),
                    DropdownMenuEntry(
                      value: 'published',
                      label: context.l10n.published,
                    ),
                    DropdownMenuEntry(
                      value: 'archived',
                      label: context.l10n.archived,
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.priceVisibleOnEshop),
                  subtitle: Text(context.l10n.priceVisibleHelp),
                  value: _priceVisibleOnEshop,
                  onChanged: (v) => setState(() => _priceVisibleOnEshop = v),
                ),

                const SizedBox(height: 12),
                if (_categories.isNotEmpty) ...[
                  DropdownMenu<int>(
                    label: Text(context.l10n.parentCategory),
                    initialSelection: _selectedParentCategoryId,
                    onSelected: (v) {
                      setState(() {
                        _selectedParentCategoryId = v;
                        _selectedCategoryId = null;
                        if (v != null) {
                          final parent = _categories
                              .where((c) => c.id == v)
                              .firstOrNull;
                          if (parent != null && parent.children.isNotEmpty) {
                            _selectedCategoryId = parent.children.first.id;
                          }
                        }
                      });
                    },
                    dropdownMenuEntries: _categories
                        .map(
                          (c) => DropdownMenuEntry<int>(
                            value: c.id,
                            label: c.name,
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  DropdownMenu<int>(
                    label: Text(context.l10n.subcategory),
                    initialSelection: _selectedCategoryId,
                    onSelected: (v) => setState(() => _selectedCategoryId = v),
                    dropdownMenuEntries: _subcategories
                        .map(
                          (c) => DropdownMenuEntry<int>(
                            value: c.id,
                            label: c.name,
                          ),
                        )
                        .toList(),
                  ),
                ],

                const SizedBox(height: 12),
                DropdownMenu<int?>(
                  label: Text(context.l10n.brandOptional),
                  initialSelection: _selectedBrandId,
                  onSelected: (v) {
                    setState(() {
                      _selectedBrandId = v;
                      if (v != null) _brandNameController.text = '';
                    });
                  },
                  dropdownMenuEntries: [
                    DropdownMenuEntry<int?>(
                      value: null,
                      label: context.l10n.none,
                    ),
                    ..._brands.map(
                      (b) =>
                          DropdownMenuEntry<int?>(value: b.id, label: b.name),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _brandNameController,
                  decoration: InputDecoration(
                    labelText: context.l10n.brandNameIfNotSelected,
                    hintText: context.l10n.leaveEmptyIfBrandChosen,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: DropdownMenu<int?>(
                        key: ValueKey(
                          'supplier-$_selectedSupplierId-${_suppliers.length}',
                        ),
                        label: Text(context.l10n.supplierOptional),
                        initialSelection: _selectedSupplierId,
                        onSelected: (v) {
                          setState(() {
                            _selectedSupplierId = v;
                            if (v != null && widget.productId == null) {
                              final supplier = _suppliers
                                  .where((s) => s.id == v)
                                  .firstOrNull;
                              if (supplier != null) {
                                _marginController.text = _formatMargin(
                                  supplier.defaultMarginPercent,
                                );
                              }
                            }
                          });
                        },
                        dropdownMenuEntries: [
                          DropdownMenuEntry<int?>(
                            value: null,
                            label: context.l10n.none,
                          ),
                          ..._suppliers.map(
                            (s) => DropdownMenuEntry<int?>(
                              value: s.id,
                              label: s.gstin == null || s.gstin!.isEmpty
                                  ? '${s.name} (${s.marginLabel})'
                                  : '${s.name} • ${s.gstin} (${s.marginLabel})',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: context.l10n.addSupplier,
                      onPressed: _addSupplier,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _marginController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: context.l10n.marginPercent,
                    helperText: context.l10n.savedOnProductHelp,
                    suffixText: '%',
                    suffixIcon: _selectedSupplierId == null
                        ? null
                        : IconButton(
                            tooltip: context.l10n.useSupplierDefault,
                            onPressed: _useSupplierDefault,
                            icon: const Icon(Icons.sync),
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.tonal(
                    onPressed: _applyMarginToPrices,
                    child: Text(context.l10n.applyMarginToSelling),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: context.l10n.descriptionOptional,
                  ),
                  maxLines: 4,
                ),

                const Divider(height: 32),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.variants,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    FilledButton.tonal(
                      onPressed: () =>
                          setState(() => _variants.add(_VariantRow.empty())),
                      child: Text(context.l10n.addVariant),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                ..._variants.asMap().entries.map((e) {
                  final idx = e.key;
                  final v = e.value;
                  return _VariantCard(
                    index: idx,
                    variant: v,
                    onRemove: () {
                      setState(() {
                        v.dispose();
                        _variants.removeAt(idx);
                        if (_variants.isEmpty) {
                          _variants.add(_VariantRow.empty());
                        }
                      });
                    },
                  );
                }),

                const Divider(height: 32),

                Text(
                  context.l10n.images,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.generateImageHelp,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: _imageBusy ? null : _generateImage,
                      icon: _imageBusy
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.auto_awesome, size: 18),
                      label: Text(
                        _imageBusy
                            ? context.l10n.generating
                            : context.l10n.generateImage,
                      ),
                    ),
                    FilledButton.tonal(
                      onPressed: _imageBusy
                          ? null
                          : () =>
                                setState(() => _images.add(_ImageRow.empty())),
                      child: Text(context.l10n.addImage),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                ..._images.asMap().entries.map((e) {
                  final idx = e.key;
                  final img = e.value;
                  return _ImageCard(
                    index: idx,
                    image: img,
                    api: _api,
                    onChanged: () => setState(() {}),
                    onRemove: () {
                      setState(() {
                        img.dispose();
                        _images.removeAt(idx);
                      });
                    },
                  );
                }),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _submit,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(context.l10n.save),
                  ),
                ),
              ],
            ),
    );
  }
}

extension _FirstOrNullExt<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

class _AttributeRow {
  final TextEditingController keyController;
  final TextEditingController valueController;

  _AttributeRow({String key = '', String value = ''})
    : keyController = TextEditingController(text: key),
      valueController = TextEditingController(text: value);

  String get keyText => keyController.text.trim();
  String get valueText => valueController.text.trim();

  void dispose() {
    keyController.dispose();
    valueController.dispose();
  }
}

class _VariantRow {
  final int? id;
  final TextEditingController skuController;
  final TextEditingController itemCodeController;
  final TextEditingController nameController;
  final TextEditingController priceController;
  final TextEditingController costPriceController;
  final TextEditingController compareAtPriceController;
  final TextEditingController stockController;
  bool isActive;
  final String? goodsDescription;
  final List<_AttributeRow> attributes;

  _VariantRow({
    this.id,
    required this.skuController,
    required this.itemCodeController,
    required this.nameController,
    required this.priceController,
    required this.costPriceController,
    required this.compareAtPriceController,
    required this.stockController,
    required this.isActive,
    this.goodsDescription,
    required this.attributes,
  });

  factory _VariantRow.empty() {
    return _VariantRow(
      id: null,
      skuController: TextEditingController(),
      itemCodeController: TextEditingController(),
      nameController: TextEditingController(),
      priceController: TextEditingController(text: '0'),
      costPriceController: TextEditingController(),
      compareAtPriceController: TextEditingController(),
      stockController: TextEditingController(text: '0'),
      isActive: true,
      attributes: [],
    );
  }

  factory _VariantRow.fromVariant(ProductVariant v) {
    return _VariantRow(
      id: v.id,
      skuController: TextEditingController(text: v.sku ?? ''),
      itemCodeController: TextEditingController(text: v.itemCode ?? ''),
      nameController: TextEditingController(text: v.name ?? ''),
      priceController: TextEditingController(text: v.price.toString()),
      costPriceController: TextEditingController(
        text: v.costPrice?.toString() ?? '',
      ),
      compareAtPriceController: TextEditingController(
        text: v.compareAtPrice?.toString() ?? '',
      ),
      stockController: TextEditingController(text: v.stock.toString()),
      isActive: v.isActive,
      goodsDescription: v.goodsDescription,
      attributes: (v.attributes ?? {}).entries
          .map(
            (e) => _AttributeRow(key: e.key, value: e.value?.toString() ?? ''),
          )
          .toList(),
    );
  }

  String get skuText => skuController.text.trim();

  Map<String, dynamic> toPayload() {
    final attrs = <String, dynamic>{};
    for (final a in attributes) {
      final k = a.keyText;
      if (k.isEmpty) continue;
      attrs[k] = a.valueText;
    }

    double parseDouble(TextEditingController c) {
      final t = c.text.trim();
      if (t.isEmpty) return 0;
      return double.tryParse(t) ?? 0;
    }

    int parseInt(TextEditingController c) {
      final t = c.text.trim();
      if (t.isEmpty) return 0;
      return int.tryParse(t) ?? 0;
    }

    final compareAt = compareAtPriceController.text.trim();

    return <String, dynamic>{
      if (id != null) 'id': id,
      'sku': skuText,
      'item_code': itemCodeController.text.trim().isEmpty
          ? null
          : itemCodeController.text.trim(),
      'name': nameController.text.trim().isEmpty
          ? null
          : nameController.text.trim(),
      'price': parseDouble(priceController),
      'cost_price': costPriceController.text.trim().isEmpty
          ? null
          : parseDouble(costPriceController),
      'compare_at_price': compareAt.isEmpty
          ? null
          : parseDouble(compareAtPriceController),
      'stock': parseInt(stockController),
      'is_active': isActive,
      'attributes': attrs,
    };
  }

  void dispose() {
    skuController.dispose();
    itemCodeController.dispose();
    nameController.dispose();
    priceController.dispose();
    costPriceController.dispose();
    compareAtPriceController.dispose();
    stockController.dispose();
    for (final a in attributes) {
      a.dispose();
    }
  }
}

class _ImageRow {
  final int? id;
  String? serverUrl;
  Uint8List? localPreviewBytes;
  bool uploading;
  final TextEditingController sortOrderController;
  bool isPrimary;

  _ImageRow({
    this.id,
    this.serverUrl,
    this.localPreviewBytes,
    this.uploading = false,
    required this.sortOrderController,
    required this.isPrimary,
  });

  factory _ImageRow.empty() {
    return _ImageRow(
      id: null,
      serverUrl: null,
      localPreviewBytes: null,
      uploading: false,
      sortOrderController: TextEditingController(text: '0'),
      isPrimary: false,
    );
  }

  factory _ImageRow.fromImage(ProductImage img) {
    return _ImageRow(
      id: img.id,
      serverUrl: img.url,
      localPreviewBytes: null,
      uploading: false,
      sortOrderController: TextEditingController(
        text: img.sortOrder.toString(),
      ),
      isPrimary: img.isPrimary,
    );
  }

  bool get hasServerUrl => serverUrl != null && serverUrl!.trim().isNotEmpty;

  Map<String, dynamic> toPayload() {
    final sortText = sortOrderController.text.trim();
    final sort = sortText.isEmpty ? 0 : int.tryParse(sortText) ?? 0;

    return <String, dynamic>{
      if (id != null) 'id': id,
      'url': serverUrl!.trim(),
      'is_primary': isPrimary,
      'sort_order': sort,
    };
  }

  void dispose() {
    sortOrderController.dispose();
  }
}

class _VariantCard extends StatelessWidget {
  final int index;
  final _VariantRow variant;
  final VoidCallback onRemove;

  const _VariantCard({
    required this.index,
    required this.variant,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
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
                  context.l10n.variantNumber(index + 1),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                IconButton(
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),

            const SizedBox(height: 12),

            TextField(
              controller: variant.skuController,
              decoration: InputDecoration(labelText: context.l10n.skuRequired),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: variant.itemCodeController,
              decoration: InputDecoration(
                labelText: context.l10n.itemCode,
                helperText: context.l10n.supplierItemCodeHelp,
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: variant.nameController,
              decoration: InputDecoration(
                labelText: context.l10n.variantNameOptional,
              ),
            ),
            if ((variant.goodsDescription ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                context.l10n.invoiceDescription,
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const SizedBox(height: 2),
              Text(variant.goodsDescription!.trim()),
            ],

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: variant.priceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.l10n.priceRequired,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: variant.costPriceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.l10n.lastPurchaseRate,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            TextField(
              controller: variant.compareAtPriceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: context.l10n.compareAtOptional,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: variant.stockController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.l10n.stockRequired,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  children: [
                    Switch(
                      value: variant.isActive,
                      onChanged: (v) {
                        variant.isActive = v;
                        (context as Element).markNeedsBuild();
                      },
                    ),
                    Text(
                      variant.isActive
                          ? context.l10n.active
                          : context.l10n.inactive,
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              context.l10n.attributes,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            if (variant.attributes.isEmpty)
              Text(
                context.l10n.noAttributesAddBelow,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),

            ...variant.attributes.asMap().entries.map((e) {
              final i = e.key;
              final attr = e.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: attr.keyController,
                        decoration: InputDecoration(
                          labelText: context.l10n.key,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: attr.valueController,
                        decoration: InputDecoration(
                          labelText: context.l10n.value,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => onRemoveAttribute(context, variant, i),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => onAddAttribute(context, variant),
                icon: const Icon(Icons.add),
                label: Text(context.l10n.addAttribute),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void onAddAttribute(BuildContext context, _VariantRow variant) {
    // We need setState from parent; use Navigator pop state? Not possible here.
    // This card is rebuilt on parent setState. Since we don't have a callback,
    // we mutate and rely on user-triggered rebuild (Save/other actions) for now.
    // To keep it correct, we pass a rebuild callback via onRemoveAttribute logic below in parent.
    // For now, we just add the row and request a frame.
    variant.attributes.add(_AttributeRow());
    (context as Element).markNeedsBuild();
  }

  void onRemoveAttribute(BuildContext context, _VariantRow variant, int idx) {
    if (idx < 0 || idx >= variant.attributes.length) return;
    final a = variant.attributes[idx];
    a.dispose();
    variant.attributes.removeAt(idx);
    (context as Element).markNeedsBuild();
  }
}

class _ImageCard extends StatelessWidget {
  final int index;
  final _ImageRow image;
  final ApiService api;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  const _ImageCard({
    required this.index,
    required this.image,
    required this.api,
    required this.onChanged,
    required this.onRemove,
  });

  Future<void> _pickAndUpload(BuildContext context) async {
    final picker = ImagePicker();
    final x = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 2048,
    );
    if (x == null) return;

    final bytes = await x.readAsBytes();
    image.localPreviewBytes = bytes;
    image.uploading = true;
    onChanged();

    try {
      final filename = x.name.isNotEmpty ? x.name : 'image.jpg';
      final path = await api.uploadShopProductImageBytes(
        bytes,
        filename: filename,
      );
      image.serverUrl = path;
      image.localPreviewBytes = null;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.uploadFailedError(e.toString()))),
        );
      }
      image.localPreviewBytes = null;
    } finally {
      image.uploading = false;
      onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget preview;
    if (image.uploading) {
      preview = const Center(child: CircularProgressIndicator(strokeWidth: 2));
    } else if (image.localPreviewBytes != null) {
      preview = Image.memory(
        image.localPreviewBytes!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    } else if (image.hasServerUrl) {
      preview = CachedNetworkImage(
        imageUrl: ApiClient.imageUrl(image.serverUrl!),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (context, url) =>
            const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        errorWidget: (context, url, error) =>
            const Center(child: Icon(Icons.broken_image_outlined)),
      );
    } else {
      preview = Center(
        child: Icon(
          Icons.add_photo_alternate_outlined,
          size: 40,
          color: theme.colorScheme.outline,
        ),
      );
    }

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
                  context.l10n.imageNumber(index + 1),
                  style: theme.textTheme.titleSmall,
                ),
                IconButton(
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: ColoredBox(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: preview,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OutlinedButton.icon(
                        onPressed: image.uploading
                            ? null
                            : () => _pickAndUpload(context),
                        icon: const Icon(Icons.upload_file, size: 18),
                        label: Text(
                          image.hasServerUrl
                              ? context.l10n.replaceImage
                              : context.l10n.chooseImage,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        image.hasServerUrl
                            ? context.l10n.imageUploaded
                            : context.l10n.pickFileFromGallery,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: image.sortOrderController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.l10n.sortOrder,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  children: [
                    Switch(
                      value: image.isPrimary,
                      onChanged: (v) {
                        image.isPrimary = v;
                        onChanged();
                      },
                    ),
                    Text(
                      image.isPrimary
                          ? context.l10n.primary
                          : context.l10n.notPrimary,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
