import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/category.dart';
import '../models/shop.dart';
import '../services/api_service.dart';
import '../l10n/l10n.dart';

class ShopOwnerImportInvoiceScreen extends StatefulWidget {
  const ShopOwnerImportInvoiceScreen({super.key});

  @override
  State<ShopOwnerImportInvoiceScreen> createState() =>
      _ShopOwnerImportInvoiceScreenState();
}

class _ShopOwnerImportInvoiceScreenState
    extends State<ShopOwnerImportInvoiceScreen> {
  final ApiService _api = ApiService();

  List<Shop> _shops = [];
  List<Category> _categories = [];
  int? _shopId;
  int? _parentCategoryId;
  int? _categoryId;
  String _status = 'published';
  bool _variantsActive = true;

  String? _fileName;
  Uint8List? _fileBytes;

  bool _loadingMeta = true;
  bool _extracting = false;
  bool _saving = false;
  String? _error;

  final List<_InvoiceProduct> _lines = [];

  final TextEditingController _globalMarginController = TextEditingController(
    text: '20',
  );
  final TextEditingController _cgstPercentController = TextEditingController(
    text: '0',
  );
  final TextEditingController _sgstPercentController = TextEditingController(
    text: '0',
  );
  final TextEditingController _igstPercentController = TextEditingController(
    text: '0',
  );
  final TextEditingController _supplierController = TextEditingController();
  final TextEditingController _gstinController = TextEditingController();
  final TextEditingController _invoiceNumberController =
      TextEditingController();
  final TextEditingController _invoiceDateController = TextEditingController();

  List<Category> get _subcategories {
    final parentId = _parentCategoryId;
    if (parentId == null) return const [];
    final parent = _categories.where((c) => c.id == parentId).firstOrNull;
    return parent?.children ?? const [];
  }

  double get _globalMargin {
    return double.tryParse(_globalMarginController.text.trim()) ?? 0;
  }

  double get _cgstPercent =>
      double.tryParse(_cgstPercentController.text.trim()) ?? 0;

  double get _sgstPercent =>
      double.tryParse(_sgstPercentController.text.trim()) ?? 0;

  double get _igstPercent =>
      double.tryParse(_igstPercentController.text.trim()) ?? 0;

  @override
  void initState() {
    super.initState();
    _loadMeta();
  }

  @override
  void dispose() {
    _globalMarginController.dispose();
    _cgstPercentController.dispose();
    _sgstPercentController.dispose();
    _igstPercentController.dispose();
    _supplierController.dispose();
    _gstinController.dispose();
    _invoiceNumberController.dispose();
    _invoiceDateController.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  Future<void> _loadMeta() async {
    setState(() {
      _loadingMeta = true;
      _error = null;
    });
    try {
      final shops = await _api.getMyShops();
      final categories = await _api.getShopCategories();
      if (!mounted) return;
      setState(() {
        _shops = shops;
        _categories = categories;
        _shopId ??= shops.isNotEmpty ? shops.first.id : null;
        _parentCategoryId ??= categories.isNotEmpty
            ? categories.first.id
            : null;
        _categoryId ??=
            categories.isNotEmpty && categories.first.children.isNotEmpty
            ? categories.first.children.first.id
            : null;
        _loadingMeta = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loadingMeta = false;
      });
    }
  }

  Future<void> _pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;
    if (file.bytes == null || file.bytes!.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.couldNotReadPdf)));
      return;
    }
    setState(() {
      _fileName = file.name;
      _fileBytes = file.bytes;
      _error = null;
    });
  }

  Future<void> _extract() async {
    final shopId = _shopId;
    final bytes = _fileBytes;
    final name = _fileName ?? 'invoice.pdf';
    if (shopId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.selectShopFirst)));
      return;
    }
    if (bytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.uploadInvoicePdfFirst)),
      );
      return;
    }

    setState(() {
      _extracting = true;
      _error = null;
    });
    try {
      final data = await _api.extractPurchaseInvoice(
        shopId: shopId,
        bytes: bytes,
        filename: name.endsWith('.pdf') ? name : '$name.pdf',
      );
      if (!mounted) return;
      for (final line in _lines) {
        line.dispose();
      }
      _lines.clear();
      final items = (data['products'] ?? data['items']) as List<dynamic>? ?? [];
      final margin = _globalMargin;
      for (final raw in items) {
        Map<String, dynamic>? map;
        if (raw is Map<String, dynamic>) {
          map = raw;
        } else if (raw is Map) {
          map = Map<String, dynamic>.from(raw);
        }
        if (map != null) {
          _lines.add(_InvoiceProduct.fromJson(map, margin));
        }
      }
      _fillHeader(data);
      _repriceLines();
      _applyCatalogFlags();
      setState(() {
        _extracting = false;
      });
      if (_lines.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.noProductsOnInvoice)),
        );
      }
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _apiError(e);
        _extracting = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _extracting = false;
      });
    }
  }

  void _applyGlobalMargin() {
    setState(_repriceLines);
  }

  void _applyCatalogFlags() {
    for (final line in _lines) {
      line.status = _status;
      for (final variant in line.variants) {
        variant.isActive = _variantsActive;
      }
    }
  }

  /// Net rate before GST is list price after discount.
  /// CGST and SGST are added on top of that. IGST is used on its own.
  void _repriceLines() {
    final margin = _globalMargin;
    final cgst = _cgstPercent;
    final sgst = _sgstPercent;
    final igst = _igstPercent;
    for (final line in _lines) {
      for (final variant in line.variants) {
        variant.applyTaxAmounts(
          cgstPercent: cgst,
          sgstPercent: sgst,
          igstPercent: igst,
        );
        if (!line.include || !variant.include) continue;
        if (!variant.costManual) {
          variant.recomputeNetRate(
            cgstPercent: cgst,
            sgstPercent: sgst,
            igstPercent: igst,
          );
        }
        if (!variant.priceManual) {
          variant.applyMargin(margin);
        }
      }
    }
  }

  Future<void> _createProducts() async {
    final shopId = _shopId;
    final categoryId = _categoryId;
    final selected = _lines
        .where((l) => l.include && l.selectedVariants.isNotEmpty)
        .toList();
    if (shopId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.selectShopFirst)));
      return;
    }
    if (categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.selectCategoryForNew)),
      );
      return;
    }
    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.selectAtLeastOneProduct)),
      );
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final result = await _api.bulkCreateProductsFromInvoice(
        shopId: shopId,
        categoryId: categoryId,
        status: _status,
        items: selected
            .map((l) => l.toPayload(marginPercent: _globalMargin))
            .toList(),
        invoice: {
          'supplier_name': _nullable(_supplierController.text),
          'supplier_gstin': _nullable(_gstinController.text),
          'invoice_number': _nullable(_invoiceNumberController.text),
          'invoice_date': _nullable(_invoiceDateController.text),
          'source_filename': _fileName,
          'margin_percent': _globalMargin,
        },
      );
      if (!mounted) return;
      final created = result['created_count'] as int? ?? 0;
      final skipped = result['skipped_count'] as int? ?? 0;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            skipped > 0
                ? context.l10n.createdSkipped(created, skipped)
                : context.l10n.createdProducts(created),
          ),
        ),
      );
      final invoice = result['purchase_invoice'];
      final invoiceId = invoice is Map ? invoice['id'] : null;
      if (invoiceId is num) {
        context.go('/owner/purchases/${invoiceId.toInt()}');
      } else {
        context.go('/owner/products');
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

  void _fillHeader(Map<String, dynamic> data) {
    _supplierController.text = (data['supplier_name'] ?? data['supplier'] ?? '')
        .toString();
    _gstinController.text = (data['supplier_gstin'] ?? '').toString();
    _invoiceNumberController.text = (data['invoice_number'] ?? '').toString();
    _invoiceDateController.text = (data['invoice_date'] ?? '').toString();

    final matched = data['matched_supplier'];
    if (matched is Map) {
      final name = (matched['name'] ?? '').toString().trim();
      final gstin = (matched['gstin'] ?? '').toString().trim();
      if (name.isNotEmpty) _supplierController.text = name;
      if (gstin.isNotEmpty) _gstinController.text = gstin;
      final rawMargin = matched['default_margin_percent'];
      final saved = rawMargin is num
          ? rawMargin.toDouble()
          : double.tryParse(rawMargin?.toString() ?? '') ?? 0;
      if (saved > 0) {
        _globalMarginController.text = saved == saved.roundToDouble()
            ? saved.toStringAsFixed(0)
            : saved.toStringAsFixed(2);
      }
    }
  }

  static String? _nullable(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _pickInvoiceDate() async {
    final parsed = DateTime.tryParse(_invoiceDateController.text.trim());
    final picked = await showDatePicker(
      context: context,
      initialDate: parsed ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked == null) return;
    setState(() {
      _invoiceDateController.text =
          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.importFromInvoice)),
      body: _loadingMeta
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_shops.isEmpty) Text(context.l10n.noShopCreateAdmin),
                Text(
                  context.l10n.uploadInvoiceHelp,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                if (_shops.length > 1)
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
                    onChanged: _extracting
                        ? null
                        : (v) => setState(() => _shopId = v),
                  )
                else if (_shops.isNotEmpty)
                  Text(context.l10n.shopColon(_shops.first.name.toString())),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _extracting ? null : _pickPdf,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(_fileName ?? context.l10n.choosePdfInvoice),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _extracting ? null : _extract,
                  icon: _extracting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: Text(
                    _extracting
                        ? context.l10n.readingInvoice
                        : context.l10n.extractProducts,
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                if (_lines.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    context.l10n.invoiceDetails,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.correctAiMisread,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _supplierController,
                    decoration: InputDecoration(
                      labelText: context.l10n.supplierName,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _gstinController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      labelText: context.l10n.supplierGstin,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _invoiceNumberController,
                    decoration: InputDecoration(
                      labelText: context.l10n.invoiceNo,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _invoiceDateController,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: context.l10n.invoiceDate,
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    onTap: _pickInvoiceDate,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    // ignore: deprecated_member_use
                    value: _parentCategoryId,
                    decoration: InputDecoration(
                      labelText: context.l10n.category,
                      border: OutlineInputBorder(),
                    ),
                    items: _categories
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        _parentCategoryId = v;
                        final children = _subcategories;
                        _categoryId = children.isNotEmpty
                            ? children.first.id
                            : v;
                      });
                    },
                  ),
                  if (_subcategories.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      // ignore: deprecated_member_use
                      value: _categoryId,
                      decoration: InputDecoration(
                        labelText: context.l10n.subcategory,
                        border: OutlineInputBorder(),
                      ),
                      items: _subcategories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.name),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _categoryId = v),
                    ),
                  ],
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    // ignore: deprecated_member_use
                    value: _status,
                    decoration: InputDecoration(
                      labelText: context.l10n.productStatusForAll,
                      helperText: context.l10n.publishedProductsHelp,
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'published',
                        child: Text(context.l10n.published),
                      ),
                      DropdownMenuItem(
                        value: 'draft',
                        child: Text(context.l10n.draft),
                      ),
                      DropdownMenuItem(
                        value: 'archived',
                        child: Text(context.l10n.archived),
                      ),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _status = v;
                        for (final line in _lines) {
                          line.status = v;
                        }
                      });
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.variantsActive),
                    subtitle: Text(context.l10n.activeVariantsHelp),
                    value: _variantsActive,
                    onChanged: (v) {
                      setState(() {
                        _variantsActive = v;
                        for (final line in _lines) {
                          for (final variant in line.variants) {
                            variant.isActive = v;
                          }
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _globalMarginController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: context.l10n.marginForAllProducts,
                      helperText: context.l10n.marginInvoiceHelp,
                      border: OutlineInputBorder(),
                      suffixText: '%',
                    ),
                    onChanged: (_) => _applyGlobalMargin(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _cgstPercentController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: context.l10n.cgst,
                            border: OutlineInputBorder(),
                            suffixText: '%',
                          ),
                          onChanged: (_) => _applyGlobalMargin(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _sgstPercentController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: context.l10n.sgst,
                            border: OutlineInputBorder(),
                            suffixText: '%',
                          ),
                          onChanged: (_) => _applyGlobalMargin(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _igstPercentController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: context.l10n.igst,
                            border: OutlineInputBorder(),
                            suffixText: '%',
                          ),
                          onChanged: (_) => _applyGlobalMargin(),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 6, left: 4),
                    child: Text(
                      context.l10n.netRateInvoiceHelp,
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.invoiceRowsGrouped(
                      _lines.fold<int>(
                        0,
                        (sum, line) => sum + line.variants.length,
                      ),
                      _lines.length,
                    ),
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.productsSelectedOf(
                      _lines
                          .where(
                            (l) => l.include && l.selectedVariants.isNotEmpty,
                          )
                          .length,
                      _lines.length,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._lines.map(_lineCard),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _saving ? null : _createProducts,
                    child: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            context.l10n.createProductsCount(
                              _lines
                                  .where(
                                    (l) =>
                                        l.include &&
                                        l.selectedVariants.isNotEmpty,
                                  )
                                  .length,
                            ),
                          ),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _lineCard(_InvoiceProduct line) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: line.include,
                  onChanged: (v) => setState(() {
                    line.include = v ?? false;
                    for (final variant in line.variants) {
                      variant.include = line.include;
                    }
                  }),
                ),
                Expanded(
                  child: TextField(
                    controller: line.nameController,
                    decoration: InputDecoration(
                      labelText: context.l10n.productName,
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 4, bottom: 8),
              child: TextField(
                controller: line.hindiNameController,
                decoration: InputDecoration(
                  labelText: context.l10n.hindiName,
                  border: const OutlineInputBorder(),
                  isDense: true,
                  suffixIcon: line.hindiBusy
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton(
                          tooltip: context.l10n.getHindiName,
                          onPressed: () => _fillLineHindi(line),
                          icon: const Icon(Icons.auto_awesome),
                        ),
                ),
              ),
            ),
            if (line.duplicate)
              Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 8),
                child: Text(
                  line.duplicateMatch == 'item_code'
                      ? context.l10n.alreadyImportedItemCode(
                          line.duplicateProductName ??
                              context.l10n.existingProduct,
                        )
                      : line.duplicateMatch == 'goods_description'
                      ? context.l10n.alreadyImported(
                          line.duplicateProductName ??
                              context.l10n.existingProduct,
                        )
                      : line.duplicateMatch == 'exact'
                      ? context.l10n.alreadyInCatalog(
                          line.duplicateProductName ??
                              context.l10n.existingProduct,
                        )
                      : context.l10n.looksSimilarTo(
                          line.duplicateProductName ??
                              context.l10n.anExistingProduct,
                        ),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 4, bottom: 8),
              child: DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: line.status,
                decoration: InputDecoration(
                  labelText: context.l10n.productStatus,
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  DropdownMenuItem(
                    value: 'published',
                    child: Text(context.l10n.published),
                  ),
                  DropdownMenuItem(
                    value: 'draft',
                    child: Text(context.l10n.draft),
                  ),
                  DropdownMenuItem(
                    value: 'archived',
                    child: Text(context.l10n.archived),
                  ),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  setState(() => line.status = v);
                },
              ),
            ),
            if ((line.brand ?? '').isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 4),
                child: Text(
                  context.l10n.brandColon(line.brand.toString()),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            if (line.variants.length > 1)
              Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 4),
                child: Text(
                  context.l10n.variantsCount(line.variants.length),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
            ...line.variants.map((variant) => _variantRow(line, variant)),
          ],
        ),
      ),
    );
  }

  Widget _variantRow(_InvoiceProduct product, _InvoiceVariant variant) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Checkbox(
                value: variant.include,
                onChanged: product.include
                    ? (v) => setState(() => variant.include = v ?? false)
                    : null,
              ),
              Expanded(
                child: TextField(
                  controller: variant.nameController,
                  decoration: InputDecoration(
                    labelText: context.l10n.variantOrSize,
                    helperText: (variant.goodsDescription ?? '').isEmpty
                        ? null
                        : variant.goodsDescription,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 40),
            child: Row(
              children: [
                Switch(
                  value: variant.isActive,
                  onChanged: (v) => setState(() => variant.isActive = v),
                ),
                Text(
                  variant.isActive
                      ? context.l10n.active
                      : context.l10n.inactive,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 40),
            child: Column(
              children: [
                TextField(
                  controller: variant.itemCodeController,
                  decoration: InputDecoration(
                    labelText: context.l10n.itemCode,
                    helperText: context.l10n.usedWithInvoiceDescription,
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: variant.hsnController,
                        decoration: InputDecoration(
                          labelText: context.l10n.hsnCode,
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: variant.qtyController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: context.l10n.qty,
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onChanged: (_) => _recalcVariant(variant),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: variant.listController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: context.l10n.listPrice,
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onChanged: (_) => _recalcVariant(variant),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: variant.discountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: context.l10n.discountPercent,
                          border: OutlineInputBorder(),
                          isDense: true,
                          suffixText: '%',
                        ),
                        onChanged: (_) => _recalcVariant(variant),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: variant.costController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: context.l10n.netRate,
                          helperText: context.l10n.afterDiscountAndGst,
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onChanged: (_) {
                          variant.costManual = true;
                          if (!variant.priceManual) {
                            variant.applyMargin(_globalMargin);
                            setState(() {});
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: variant.priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: context.l10n.sellingPrice,
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onChanged: (_) => variant.priceManual = true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: variant.cgstController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: context.l10n.cgst,
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: variant.sgstController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: context.l10n.sgst,
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: variant.igstController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: context.l10n.igst,
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _fillLineHindi(_InvoiceProduct line) async {
    final name = line.nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.enterProductNameFirst)),
      );
      return;
    }
    setState(() => line.hindiBusy = true);
    try {
      final hindi = await _api.suggestProductHindiName(name);
      if (!mounted) return;
      setState(() => line.hindiNameController.text = hindi);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.couldNotGetHindiName)),
      );
    } finally {
      if (mounted) setState(() => line.hindiBusy = false);
    }
  }

  void _recalcVariant(_InvoiceVariant variant) {
    if (!variant.costManual) {
      variant.recomputeNetRate(
        cgstPercent: _cgstPercent,
        sgstPercent: _sgstPercent,
        igstPercent: _igstPercent,
      );
    }
    if (!variant.priceManual) {
      variant.applyMargin(_globalMargin);
    }
    variant.applyTaxAmounts(
      cgstPercent: _cgstPercent,
      sgstPercent: _sgstPercent,
      igstPercent: _igstPercent,
    );
    setState(() {});
  }
}

extension _FirstOrNullExt<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

class _InvoiceProduct {
  _InvoiceProduct({
    required this.nameController,
    required this.hindiNameController,
    required this.variants,
    this.brand,
    this.include = true,
    this.duplicate = false,
    this.duplicateMatch,
    this.duplicateProductId,
    this.duplicateProductName,
  });

  factory _InvoiceProduct.fromJson(Map<String, dynamic> json, double margin) {
    final duplicate = json['duplicate'] == true;
    final rawVariants = json['variants'];
    final variants = <_InvoiceVariant>[];
    if (rawVariants is List && rawVariants.isNotEmpty) {
      for (final raw in rawVariants) {
        if (raw is Map) {
          variants.add(
            _InvoiceVariant.fromJson(Map<String, dynamic>.from(raw), margin),
          );
        }
      }
    }
    if (variants.isEmpty) {
      variants.add(_InvoiceVariant.fromJson(json, margin));
    }
    return _InvoiceProduct(
      nameController: TextEditingController(
        text: (json['name'] ?? '').toString(),
      ),
      hindiNameController: TextEditingController(
        text: (json['name_hi'] ?? '').toString(),
      ),
      variants: variants,
      brand: _nullableText(json['brand']),
      include: json['include'] == true || !duplicate,
      duplicate: duplicate,
      duplicateMatch: json['duplicate_match'] as String?,
      duplicateProductId: json['duplicate_product_id'] as int?,
      duplicateProductName: json['duplicate_product_name'] as String?,
    );
  }

  final TextEditingController nameController;
  final TextEditingController hindiNameController;
  final List<_InvoiceVariant> variants;
  final String? brand;
  String status = 'published';
  bool include;
  final bool duplicate;
  final String? duplicateMatch;
  final int? duplicateProductId;
  final String? duplicateProductName;
  bool hindiBusy = false;

  List<_InvoiceVariant> get selectedVariants =>
      variants.where((v) => v.include).toList();

  Map<String, dynamic> toPayload({required double marginPercent}) {
    final selected = selectedVariants;
    String? hsn;
    for (final variant in selected) {
      final value = variant.hsnController.text.trim();
      if (value.isNotEmpty) {
        hsn = value;
        break;
      }
    }
    return {
      'name': nameController.text.trim(),
      'name_hi': hindiNameController.text.trim().isEmpty
          ? null
          : hindiNameController.text.trim(),
      'brand': brand,
      'status': status,
      'hsn_code': hsn,
      'margin_percent': marginPercent,
      'skip_if_duplicate': duplicate,
      'variants': selected.map((v) => v.toPayload()).toList(),
    };
  }

  void dispose() {
    nameController.dispose();
    hindiNameController.dispose();
    for (final variant in variants) {
      variant.dispose();
    }
  }

  static String? _nullableText(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return null;
    return text;
  }
}

class _InvoiceVariant {
  _InvoiceVariant({
    required this.nameController,
    required this.itemCodeController,
    required this.hsnController,
    required this.qtyController,
    required this.listController,
    required this.discountController,
    required this.costController,
    required this.priceController,
    required this.cgstController,
    required this.sgstController,
    required this.igstController,
    this.sku,
    this.unit,
    this.goodsDescription,
    this.attributes = const {},
    this.costManual = false,
    this.isActive = true,
  });

  factory _InvoiceVariant.fromJson(Map<String, dynamic> json, double margin) {
    final list = _toDouble(json['list_price']);
    final discount = _toDouble(json['discount_percent']);
    var cost = _toDouble(json['cost_price']);
    final computed = list > 0
        ? double.parse((list * (1 - discount / 100)).toStringAsFixed(2))
        : cost;
    if (cost <= 0) {
      cost = computed;
    }
    final qty = _toInt(json['quantity']);
    final attributesRaw = json['attributes'];
    final attributes = <String, String>{};
    if (attributesRaw is Map) {
      attributesRaw.forEach((key, value) {
        if (value != null) {
          attributes[key.toString()] = value.toString();
        }
      });
    }
    return _InvoiceVariant(
      nameController: TextEditingController(
        text: (json['name'] ?? json['spec'] ?? '').toString(),
      ),
      itemCodeController: TextEditingController(
        text: (json['item_code'] ?? '').toString(),
      ),
      hsnController: TextEditingController(
        text: (json['hsn_code'] ?? '').toString(),
      ),
      qtyController: TextEditingController(text: qty.toString()),
      listController: TextEditingController(
        text: (list > 0 ? list : cost).toStringAsFixed(2),
      ),
      discountController: TextEditingController(
        text: discount.toStringAsFixed(2),
      ),
      costController: TextEditingController(text: cost.toStringAsFixed(2)),
      priceController: TextEditingController(
        text: _sellingFrom(cost, margin).toStringAsFixed(0),
      ),
      cgstController: TextEditingController(
        text: _toDouble(json['cgst_amount']).toStringAsFixed(2),
      ),
      sgstController: TextEditingController(
        text: _toDouble(json['sgst_amount']).toStringAsFixed(2),
      ),
      igstController: TextEditingController(
        text: _toDouble(json['igst_amount']).toStringAsFixed(2),
      ),
      sku: json['sku']?.toString(),
      unit: json['unit']?.toString(),
      goodsDescription: _InvoiceProduct._nullableText(
        json['goods_description'],
      ),
      attributes: attributes,
      costManual: false,
      isActive: true,
    );
  }

  final TextEditingController nameController;
  final TextEditingController itemCodeController;
  final TextEditingController hsnController;
  final TextEditingController qtyController;
  final TextEditingController listController;
  final TextEditingController discountController;
  final TextEditingController costController;
  final TextEditingController priceController;
  final TextEditingController cgstController;
  final TextEditingController sgstController;
  final TextEditingController igstController;
  final String? sku;
  final String? unit;
  final String? goodsDescription;
  final Map<String, String> attributes;
  bool include = true;
  bool isActive;
  bool priceManual = false;
  bool costManual;

  void recomputeNetRate({
    required double cgstPercent,
    required double sgstPercent,
    required double igstPercent,
  }) {
    final list = double.tryParse(listController.text.trim()) ?? 0;
    if (list <= 0) return;
    final discount = double.tryParse(discountController.text.trim()) ?? 0;
    final beforeTax = list * (1 - discount / 100);
    final taxPercent = igstPercent > 0
        ? igstPercent
        : cgstPercent + sgstPercent;
    costController.text = (beforeTax * (1 + taxPercent / 100)).toStringAsFixed(
      2,
    );
  }

  void applyMargin(double margin) {
    final cost = double.tryParse(costController.text.trim()) ?? 0;
    priceController.text = _sellingFrom(cost, margin).toStringAsFixed(0);
  }

  /// Line tax amount = discounted list price × GST % × quantity.
  void applyTaxAmounts({
    required double cgstPercent,
    required double sgstPercent,
    required double igstPercent,
  }) {
    final list = double.tryParse(listController.text.trim()) ?? 0;
    final discount = double.tryParse(discountController.text.trim()) ?? 0;
    final qty = double.tryParse(qtyController.text.trim()) ?? 0;
    final beforeTax = list * (1 - discount / 100);
    if (igstPercent > 0) {
      cgstController.text = '0.00';
      sgstController.text = '0.00';
      igstController.text = (beforeTax * igstPercent / 100 * qty)
          .toStringAsFixed(2);
      return;
    }
    cgstController.text = (beforeTax * cgstPercent / 100 * qty).toStringAsFixed(
      2,
    );
    sgstController.text = (beforeTax * sgstPercent / 100 * qty).toStringAsFixed(
      2,
    );
    igstController.text = '0.00';
  }

  Map<String, dynamic> toPayload() {
    final attrs = Map<String, String>.from(attributes);
    final unit = this.unit?.trim();
    if (unit != null && unit.isNotEmpty) {
      attrs.putIfAbsent('unit', () => unit);
    }
    final hsn = hsnController.text.trim();
    return {
      'name': nameController.text.trim().isEmpty
          ? null
          : nameController.text.trim(),
      'goods_description': (goodsDescription ?? '').trim().isEmpty
          ? null
          : goodsDescription!.trim(),
      'item_code': itemCodeController.text.trim().isEmpty
          ? null
          : itemCodeController.text.trim(),
      'quantity': int.tryParse(qtyController.text.trim()) ?? 0,
      'hsn_code': hsn.isEmpty ? null : hsn,
      'list_price': double.tryParse(listController.text.trim()) ?? 0,
      'discount_percent': double.tryParse(discountController.text.trim()) ?? 0,
      'cost_price': double.tryParse(costController.text.trim()) ?? 0,
      'selling_price': double.tryParse(priceController.text.trim()) ?? 0,
      'cgst_amount': double.tryParse(cgstController.text.trim()) ?? 0,
      'sgst_amount': double.tryParse(sgstController.text.trim()) ?? 0,
      'igst_amount': double.tryParse(igstController.text.trim()) ?? 0,
      'sku': sku,
      'unit': unit,
      'is_active': isActive,
      'attributes': attrs,
    };
  }

  void dispose() {
    nameController.dispose();
    itemCodeController.dispose();
    hsnController.dispose();
    qtyController.dispose();
    listController.dispose();
    discountController.dispose();
    costController.dispose();
    priceController.dispose();
    cgstController.dispose();
    sgstController.dispose();
    igstController.dispose();
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 1;
  }

  /// Net rate + margin %, then round half up to the nearest rupee.
  /// 125.49 → 125, 125.50 → 126, 125.67 → 126, 125.00 → 125.
  static double _sellingFrom(double cost, double margin) {
    final raw = cost * (1 + margin / 100);
    if (!raw.isFinite || raw < 0) return 0;
    final twoDp = double.parse(raw.toStringAsFixed(2));
    return twoDp.roundToDouble();
  }
}
