import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../services/api_service.dart';
import '../widgets/product_name_text.dart';
import '../l10n/l10n.dart';

class PartnerRewardGrantDetailScreen extends StatefulWidget {
  final int grantId;

  const PartnerRewardGrantDetailScreen({super.key, required this.grantId});

  @override
  State<PartnerRewardGrantDetailScreen> createState() =>
      _PartnerRewardGrantDetailScreenState();
}

class _PartnerRewardGrantDetailScreenState
    extends State<PartnerRewardGrantDetailScreen> {
  final ApiService _api = ApiService();
  Map<String, dynamic>? _grant;
  bool _loading = true;
  String? _error;

  static final DateFormat _dateFmt = DateFormat('d MMM yyyy, h:mm a');

  @override
  void initState() {
    super.initState();
    _load();
  }

  static String _formatDate(dynamic raw) {
    if (raw == null) return '';
    var s = raw.toString().trim();
    if (s.isEmpty) return '';
    final bad = RegExp(r'^(\d{4})-(\d{2})(\d{2})T');
    final m = bad.firstMatch(s);
    if (m != null) {
      s = '${m[1]}-${m[2]}-${m[3]}T${s.substring(m.end)}';
    }
    final dt = DateTime.tryParse(s);
    if (dt != null) {
      return _dateFmt.format(dt.toLocal());
    }
    return s;
  }

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  static String _offlineBillSourceLabel(
    BuildContext context,
    Map<String, dynamic>? grant,
    Map<String, dynamic>? offlineBill,
  ) {
    final raw =
        (offlineBill?['order_number'] ?? offlineBill?['bill_number'] ?? '')
            .toString()
            .trim()
            .replaceFirst(RegExp(r'^BILL-'), '');
    if (raw.isNotEmpty) {
      return context.l10n.orderHash(raw.toString());
    }
    final id = grant?['offline_bill_id'] ?? offlineBill?['id'] ?? '—';
    return context.l10n.orderOb(id.toString());
  }

  static bool _isSourceNote(String notes) {
    return RegExp(
      r'^(offline bill\s*#\s*\d+|order\s*#.+)$',
      caseSensitive: false,
    ).hasMatch(notes);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final grant = await _api.getPartnerRewardGrant(widget.grantId);
      if (!mounted) return;
      setState(() {
        _grant = grant;
        _loading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _error =
            e.response?.data?.toString() ??
            e.message ??
            context.l10n.failedToLoad;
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

  @override
  Widget build(BuildContext context) {
    final grant = _grant;
    final order = grant?['order'] as Map<String, dynamic>?;
    final offlineBill = grant?['offline_bill'] as Map<String, dynamic>?;
    final title = order != null
        ? context.l10n.orderHash(
            grant?['order_id'] ?? order['id'] ?? '—'.toString(),
          )
        : (offlineBill != null || grant?['offline_bill_id'] != null)
        ? _offlineBillSourceLabel(context, grant, offlineBill)
        : context.l10n.rewardGrant;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/partner/rewards'),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _load,
                      child: Text(context.l10n.retry),
                    ),
                  ],
                ),
              ),
            )
          : grant == null
          ? Center(child: Text(context.l10n.notFound))
          : _body(context, grant, order),
      bottomNavigationBar: !_loading && grant != null && order != null
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: FilledButton.icon(
                  onPressed: () => _startReorder(grant, order),
                  icon: const Icon(Icons.replay),
                  label: Text(context.l10n.reorder),
                ),
              ),
            )
          : null,
    );
  }

  void _startReorder(Map<String, dynamic> grant, Map<String, dynamic> order) {
    final items = (order['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    if (items.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.noProductsToReorder)));
      return;
    }

    final shop =
        grant['shop'] as Map<String, dynamic>? ??
        order['shop'] as Map<String, dynamic>?;
    final customer =
        grant['customer'] as Map<String, dynamic>? ??
        order['customer'] as Map<String, dynamic>?;

    context.push(
      '/partner/orders/create',
      extra: <String, dynamic>{
        'shop_id': shop?['id'] ?? order['shop_id'],
        'address_id': order['address_id'],
        'customer': customer,
        'items': items,
      },
    );
  }

  Widget _body(
    BuildContext context,
    Map<String, dynamic> grant,
    Map<String, dynamic>? order,
  ) {
    final items = (order?['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    final shop = grant['shop'] as Map<String, dynamic>?;
    final grantedBy = grant['granted_by'] as Map<String, dynamic>?;
    final customer = grant['customer'] as Map<String, dynamic>?;
    final customerName = (customer?['name'] ?? '').toString().trim();
    final notes = (grant['notes'] ?? '').toString().trim();
    final showNotes = notes.isNotEmpty && !_isSourceNote(notes);
    final when = _formatDate(grant['created_at']);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final isOfflineBill =
        order == null &&
        (grant['offline_bill'] != null || grant['offline_bill_id'] != null);

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        itemCount: items.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.ptsPlus(
                            (grant['points'] ?? 0).toString(),
                          ),
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (customerName.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            context.l10n.customerColon(customerName),
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          [
                            if (shop != null &&
                                (shop['name']?.toString().isNotEmpty ?? false))
                              shop['name'].toString(),
                            if (grantedBy != null)
                              context.l10n.byName(grantedBy['name'].toString()),
                            if (when.isNotEmpty) when,
                          ].join(' · '),
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: muted),
                        ),
                        if (showNotes) ...[
                          const SizedBox(height: 8),
                          Text(
                            notes,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (!isOfflineBill) ...[
                  const SizedBox(height: 16),
                  Text(
                    items.isEmpty
                        ? context.l10n.items
                        : context.l10n.itemsCount(items.length),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (items.isEmpty)
                    Card(
                      child: ListTile(
                        title: Text(context.l10n.noProductsOnThisOrder),
                      ),
                    ),
                ],
              ],
            );
          }

          return _itemRow(context, items[index - 1]);
        },
      ),
    );
  }

  Widget _itemRow(BuildContext context, Map<String, dynamic> item) {
    final name = (item['name'] ?? '').toString().trim();
    if (name.isEmpty) return const SizedBox.shrink();
    final qty = _parseInt(item['quantity']);
    final hindiRaw = item['name_hi'];
    final hindi = hindiRaw is String ? hindiRaw.trim() : '';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ProductNameText(
                name,
                hindi: hindi.isEmpty ? null : hindi,
                maxLines: 3,
                hindiMaxLines: 2,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              context.l10n.qtyTimes(qty),
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
