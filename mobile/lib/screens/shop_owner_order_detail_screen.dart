import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/order.dart';
import '../services/api_service.dart';
import '../widgets/product_name_text.dart';
import '../l10n/l10n.dart';

class ShopOwnerOrderDetailScreen extends StatefulWidget {
  final int orderId;

  const ShopOwnerOrderDetailScreen({super.key, required this.orderId});

  @override
  State<ShopOwnerOrderDetailScreen> createState() =>
      _ShopOwnerOrderDetailScreenState();
}

class _ShopOwnerOrderDetailScreenState
    extends State<ShopOwnerOrderDetailScreen> {
  final ApiService _api = ApiService();
  Order? _order;
  bool _loading = true;
  String? _error;

  String? _status;
  String? _paymentStatus;
  bool _saving = false;
  bool _grantingReward = false;

  final _statuses = const [
    'pending',
    'processing',
    'shipped',
    'delivered',
    'cancelled',
  ];
  final _paymentStatuses = const ['pending', 'paid', 'failed', 'refunded'];

  static final _dateTimeFmt = DateFormat.yMMMd().add_jm();

  String _formatDateTime(DateTime? d) {
    if (d == null) return '—';
    return _dateTimeFmt.format(d.toLocal());
  }

  Widget _infoLine(BuildContext context, String label, String value) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final o = await _api.getShopOrder(widget.orderId);
      if (!mounted) return;
      setState(() {
        _order = o;
        _status = o.status;
        _paymentStatus = o.paymentStatus;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _update() async {
    if (_order == null || _status == null || _paymentStatus == null) return;
    setState(() => _saving = true);
    try {
      await _api.updateShopOrder(
        widget.orderId,
        status: _status!,
        paymentStatus: _paymentStatus!,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.orderUpdated)));
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.updateFailed(e.toString()))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _grantReward() async {
    final order = _order;
    if (order == null || order.electrician == null) return;

    final pointsController = TextEditingController();
    final notesController = TextEditingController();
    String? validationError;

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(context.l10n.grantRewardPoints),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: pointsController,
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: false,
                      decimal: false,
                    ),
                    decoration: InputDecoration(
                      labelText: context.l10n.pointsToGrant,
                      errorText: validationError,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: context.l10n.notesOptional,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(context.l10n.cancel),
                ),
                FilledButton(
                  onPressed: () {
                    final points = int.tryParse(pointsController.text.trim());
                    if (points == null || points < 1) {
                      setDialogState(
                        () =>
                            validationError = context.l10n.enterValidNumberMin1,
                      );
                      return;
                    }
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: Text(context.l10n.grant),
                ),
              ],
            );
          },
        );
      },
    );

    if (submitted != true || !mounted) return;

    final points = int.parse(pointsController.text.trim());
    final notes = notesController.text.trim();

    setState(() => _grantingReward = true);
    try {
      await _api.grantShopOrderReward(
        widget.orderId,
        points: points,
        notes: notes.isEmpty ? null : notes,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.grantedRewardPoints(points))),
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.grantRewardFailed(e.toString()))),
      );
    } finally {
      if (mounted) setState(() => _grantingReward = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    final currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          order != null
              ? context.l10n.orderHash(order.id.toString())
              : context.l10n.order,
        ),
      ),
      body: _loading && order == null
          ? const Center(child: CircularProgressIndicator())
          : _error != null && order == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_error!),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _load,
                    child: Text(context.l10n.retry),
                  ),
                ],
              ),
            )
          : order == null
          ? Center(child: Text(context.l10n.notFound))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.orderSummary,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        _infoLine(
                          context,
                          context.l10n.orderDate,
                          _formatDateTime(order.createdAt),
                        ),
                        _infoLine(
                          context,
                          context.l10n.lastUpdated,
                          _formatDateTime(order.updatedAt),
                        ),
                        _infoLine(
                          context,
                          context.l10n.orderStatus,
                          order.status,
                        ),
                        _infoLine(
                          context,
                          context.l10n.paymentStatus,
                          order.paymentStatus,
                        ),
                        if (order.shop != null)
                          _infoLine(
                            context,
                            context.l10n.shop,
                            order.shop!.name,
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                Text(
                  context.l10n.customer,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: order.customer != null
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _infoLine(
                                context,
                                context.l10n.name,
                                order.customer!.name,
                              ),
                              _infoLine(
                                context,
                                context.l10n.email,
                                order.customer!.email,
                              ),
                              if (order.customer!.phone != null &&
                                  order.customer!.phone!.trim().isNotEmpty)
                                _infoLine(
                                  context,
                                  context.l10n.phone,
                                  order.customer!.phone!.trim(),
                                ),
                            ],
                          )
                        : Text(
                            context.l10n.noCustomerAccountLinked,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                  ),
                ),

                const SizedBox(height: 16),
                Text(
                  context.l10n.electrician,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: order.electrician != null
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _infoLine(
                                context,
                                context.l10n.name,
                                order.electrician!.name,
                              ),
                              _infoLine(
                                context,
                                context.l10n.email,
                                order.electrician!.email,
                              ),
                              if (order.electrician!.phone != null &&
                                  order.electrician!.phone!.trim().isNotEmpty)
                                _infoLine(
                                  context,
                                  context.l10n.phone,
                                  order.electrician!.phone!.trim(),
                                ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: _grantingReward
                                      ? null
                                      : _grantReward,
                                  icon: _grantingReward
                                      ? const SizedBox(
                                          height: 16,
                                          width: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.stars_rounded),
                                  label: Text(
                                    _grantingReward
                                        ? context.l10n.granting
                                        : context.l10n.grantRewardPoints,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Text(
                            context.l10n.noElectricianLinked,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                  ),
                ),

                const SizedBox(height: 16),
                if (order.address != null) ...[
                  Text(
                    context.l10n.shippingAddressTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(order.address!.fullAddress),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                Text(
                  context.l10n.items,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...order.items.map((item) {
                  return ListTile(
                    title: ProductNameText(item.name, hindi: item.nameHi),
                    subtitle: Text(
                      context.l10n.qtyLabel(item.quantity.toString()),
                    ),
                    trailing: Text(
                      currency.format(item.total),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                }),

                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(context.l10n.subtotal),
                            Text(currency.format(order.subtotal)),
                          ],
                        ),
                        if (order.discountTotal > 0) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(context.l10n.discount),
                              Text(
                                '- ${currency.format(order.discountTotal)}',
                                style: const TextStyle(color: Colors.green),
                              ),
                            ],
                          ),
                        ],
                        if (order.shippingTotal > 0) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(context.l10n.shipping),
                              Text(currency.format(order.shippingTotal)),
                            ],
                          ),
                        ],
                        if (order.taxTotal > 0) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(context.l10n.tax),
                              Text(currency.format(order.taxTotal)),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const Divider(height: 32),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.updateOrder,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        DropdownMenu<String>(
                          label: Text(context.l10n.orderStatus),
                          initialSelection: _status,
                          onSelected: (v) => setState(() => _status = v),
                          dropdownMenuEntries: _statuses
                              .map(
                                (s) => DropdownMenuEntry<String>(
                                  value: s,
                                  label: s,
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 12),
                        DropdownMenu<String>(
                          label: Text(context.l10n.paymentStatus),
                          initialSelection: _paymentStatus,
                          onSelected: (v) => setState(() => _paymentStatus = v),
                          dropdownMenuEntries: _paymentStatuses
                              .map(
                                (s) => DropdownMenuEntry<String>(
                                  value: s,
                                  label: s,
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _saving ? null : _update,
                            child: _saving
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(context.l10n.update),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.total,
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      currency.format(order.grandTotal),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
