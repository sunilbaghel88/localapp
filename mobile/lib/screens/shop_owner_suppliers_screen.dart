import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/shop.dart';
import '../models/shop_supplier.dart';
import '../services/api_service.dart';

class ShopOwnerSuppliersScreen extends StatefulWidget {
  const ShopOwnerSuppliersScreen({super.key});

  @override
  State<ShopOwnerSuppliersScreen> createState() =>
      _ShopOwnerSuppliersScreenState();
}

class _ShopOwnerSuppliersScreenState extends State<ShopOwnerSuppliersScreen> {
  final ApiService _api = ApiService();
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  List<Shop> _shops = [];
  List<ShopSupplier> _suppliers = [];
  int? _shopId;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final shops = await _api.getMyShops();
      if (!mounted) return;
      setState(() {
        _shops = shops;
        _shopId ??= shops.isNotEmpty ? shops.first.id : null;
      });
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _load() async {
    final shopId = _shopId;
    if (shopId == null) {
      setState(() {
        _suppliers = [];
        _loading = false;
        _error = _shops.isEmpty
            ? 'No shop found for this account. Create a shop first.'
            : null;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _api.getShopSuppliers(
        shopId: shopId,
        q: _searchController.text,
      );
      if (!mounted) return;
      setState(() {
        _suppliers = list;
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

  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), _load);
  }

  Future<void> _openForm({int? id}) async {
    final path = id == null
        ? '/owner/suppliers/create${_shopId != null ? '?shop_id=$_shopId' : ''}'
        : '/owner/suppliers/$id';
    await context.push(path);
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Suppliers & margins'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/home'),
        ),
        actions: [
          IconButton(
            tooltip: 'Add supplier',
            icon: const Icon(Icons.add),
            onPressed: _shopId == null ? null : () => _openForm(),
          ),
        ],
      ),
      floatingActionButton: _shopId == null
          ? null
          : FloatingActionButton(
              onPressed: () => _openForm(),
              child: const Icon(Icons.add),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              children: [
                if (_shops.length > 1)
                  DropdownButtonFormField<int>(
                    // ignore: deprecated_member_use
                    value: _shopId,
                    decoration: const InputDecoration(
                      labelText: 'Shop',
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
                    onChanged: (v) {
                      setState(() => _shopId = v);
                      _load();
                    },
                  ),
                if (_shops.length > 1) const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    labelText: 'Search suppliers',
                    hintText: 'Name or GSTIN',
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _load();
                            },
                          ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (_loading && _suppliers.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _suppliers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: _load, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (_suppliers.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            Icon(
              Icons.local_shipping_outlined,
              size: 56,
              color: Colors.black38,
            ),
            SizedBox(height: 12),
            Text(
              'No suppliers yet',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Suppliers are created automatically when you import an invoice. You can also add one here and set a default margin for all of their products.',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
        itemCount: _suppliers.length,
        itemBuilder: (context, i) {
          final s = _suppliers[i];
          final subtitle = [
            if ((s.gstin ?? '').trim().isNotEmpty) s.gstin!.trim(),
            'Margin ${s.marginLabel}',
            '${s.productsCount} product${s.productsCount == 1 ? '' : 's'}',
          ].join(' • ');
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.local_shipping_outlined),
              ),
              title: Text(s.name),
              subtitle: Text(subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openForm(id: s.id),
            ),
          );
        },
      ),
    );
  }
}
