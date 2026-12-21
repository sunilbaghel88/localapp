import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../services/api_service.dart';
import '../l10n/l10n.dart';

/// Reward points history (order-wise grants) for the logged-in partner.
class PartnerRewardsScreen extends StatefulWidget {
  const PartnerRewardsScreen({super.key});

  @override
  State<PartnerRewardsScreen> createState() => _PartnerRewardsScreenState();
}

class _PartnerRewardsScreenState extends State<PartnerRewardsScreen> {
  final ApiService _api = ApiService();
  List<Map<String, dynamic>> _rows = [];
  List<Map<String, dynamic>> _redemptions = [];
  List<Map<String, dynamic>> _shops = [];
  int _currentPoints = 0;
  int _totalGrantedAudit = 0;
  bool _loading = true;
  bool _submittingRedeem = false;
  String? _error;

  static final DateFormat _dateFmt = DateFormat('d MMM yyyy, h:mm a');

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Normalizes odd API date strings and formats for display in local time.
  static String _formatDate(dynamic raw) {
    if (raw == null) return '';
    var s = raw.toString().trim();
    if (s.isEmpty) return '';
    // Fix malformed ISO-like strings (e.g. "2026-0302T..." → "2026-03-02T...")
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

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final grantsJson = await _api.getPartnerRewardGrants(
        page: 1,
        perPage: 50,
      );
      final redemptionJson = await _api.getPartnerRewardRedemptions(
        page: 1,
        perPage: 20,
      );
      final shops = await _api.getPartnerShops();
      if (!mounted) return;
      final list = (grantsJson['data'] as List<dynamic>? ?? [])
          .map((e) => e as Map<String, dynamic>)
          .toList();
      final redemptionList = (redemptionJson['data'] as List<dynamic>? ?? [])
          .map((e) => e as Map<String, dynamic>)
          .toList();
      setState(() {
        _rows = list;
        _redemptions = redemptionList;
        _shops = shops.map((s) => {'id': s.id, 'name': s.name}).toList();
        _currentPoints = _parseInt(grantsJson['current_points']);
        _totalGrantedAudit = _parseInt(grantsJson['total_granted_audit']);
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

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  static String _offlineBillSourceLabel(
    BuildContext context,
    Map<String, dynamic> grant,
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
    final id = grant['offline_bill_id'] ?? offlineBill?['id'] ?? '—';
    return context.l10n.orderOb(id.toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.rewardPointsLabel),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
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
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSummaryCards(context),
                  const SizedBox(height: 16),
                  _buildRedeemCard(context),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.redemptionRequests,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (_redemptions.isEmpty)
                    Card(
                      child: ListTile(
                        title: Text(context.l10n.noRedemptionRequestsYet),
                      ),
                    )
                  else
                    ..._redemptions.map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _redemptionTile(context, r),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.rewardGrantsHistory,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (_rows.isEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 48),
                      child: Center(
                        child: Text(context.l10n.noRewardPointsYet),
                      ),
                    )
                  else
                    ..._rows.map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _grantTile(context, r),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildRedeemCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.redeemPoints,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(context.l10n.sendRequestCashOrGift),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _shops.isEmpty || _submittingRedeem
                    ? null
                    : _openRedeemDialog,
                icon: const Icon(Icons.redeem),
                label: Text(
                  _shops.isEmpty
                      ? context.l10n.noLinkedShop
                      : context.l10n.requestRedemption,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openRedeemDialog() async {
    if (_shops.isEmpty) return;
    final formKey = GlobalKey<FormState>();
    final pointsController = TextEditingController();
    final noteController = TextEditingController();
    int selectedShopId = _parseInt(_shops.first['id']);
    String redemptionType = 'cash';

    final shouldSubmit =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(context.l10n.requestRedemption),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: selectedShopId,
                      decoration: InputDecoration(labelText: context.l10n.shop),
                      items: _shops
                          .map(
                            (s) => DropdownMenuItem<int>(
                              value: _parseInt(s['id']),
                              child: Text((s['name'] ?? '').toString()),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => selectedShopId = v ?? selectedShopId,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: pointsController,
                      decoration: InputDecoration(
                        labelText: context.l10n.points,
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        if (n == null || n <= 0) {
                          return context.l10n.enterValidPoints;
                        }
                        if (n > _currentPoints) {
                          return context.l10n.exceedsCurrentBalance;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: redemptionType,
                      decoration: InputDecoration(labelText: context.l10n.type),
                      items: [
                        DropdownMenuItem(
                          value: 'cash',
                          child: Text(context.l10n.cash),
                        ),
                        DropdownMenuItem(
                          value: 'gift',
                          child: Text(context.l10n.gift),
                        ),
                      ],
                      onChanged: (v) => redemptionType = v ?? 'cash',
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: noteController,
                      decoration: InputDecoration(
                        labelText: context.l10n.noteOptional,
                      ),
                      minLines: 1,
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(context.l10n.cancel),
              ),
              FilledButton(
                onPressed: () {
                  if (formKey.currentState?.validate() ?? false) {
                    Navigator.pop(ctx, true);
                  }
                },
                child: Text(context.l10n.submit),
              ),
            ],
          ),
        ) ??
        false;

    if (!shouldSubmit || !mounted) return;

    setState(() => _submittingRedeem = true);
    try {
      await _api.createPartnerRewardRedemption(
        shopId: selectedShopId,
        requestedPoints: int.parse(pointsController.text.trim()),
        redemptionType: redemptionType,
        note: noteController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.redemptionRequestSubmitted)),
      );
      await _load();
    } on DioException catch (e) {
      if (!mounted) return;
      final msg = (e.response?.data is Map<String, dynamic>)
          ? ((e.response?.data['message'] ?? e.message)?.toString() ??
                context.l10n.requestFailed)
          : (e.message ?? context.l10n.requestFailed);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } finally {
      if (mounted) {
        setState(() => _submittingRedeem = false);
      }
    }
  }

  Widget _redemptionTile(BuildContext context, Map<String, dynamic> r) {
    final shop = r['shop'] as Map<String, dynamic>?;
    final status = (r['status'] ?? 'pending').toString();
    final note =
        (status == 'rejected'
                ? (r['rejection_reason']?.toString() ?? '')
                : (r['note']?.toString() ?? ''))
            .trim();
    final created = _formatDate(r['created_at']);

    Color chipBg;
    Color chipFg;
    switch (status) {
      case 'approved':
        chipBg = Colors.green.shade100;
        chipFg = Colors.green.shade900;
        break;
      case 'rejected':
        chipBg = Colors.red.shade100;
        chipFg = Colors.red.shade900;
        break;
      default:
        chipBg = Colors.amber.shade100;
        chipFg = Colors.amber.shade900;
    }

    return Card(
      child: ListTile(
        title: Text(
          context.l10n.ptsMinusType(
            _parseInt(r['requested_points']).toString(),
            (r['redemption_type'] ?? '').toString().toUpperCase(),
          ),
        ),
        subtitle: Text(
          [
            if (shop != null && (shop['name']?.toString().isNotEmpty ?? false))
              shop['name'].toString(),
            if (created.isNotEmpty) created,
            if (note.isNotEmpty) note,
          ].join(' · '),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: chipBg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            status[0].toUpperCase() + status.substring(1),
            style: TextStyle(
              color: chipFg,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.availablePoints,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$_currentPoints',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.totalPointsEarned,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$_totalGrantedAudit',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _grantTile(BuildContext context, Map<String, dynamic> r) {
    final order = r['order'] as Map<String, dynamic>?;
    final offlineBill = r['offline_bill'] as Map<String, dynamic>?;
    final shop =
        r['shop'] as Map<String, dynamic>? ??
        (order != null ? order['shop'] : null) as Map<String, dynamic>? ??
        (offlineBill != null ? offlineBill['shop'] : null)
            as Map<String, dynamic>?;
    final grantedBy = r['granted_by'] as Map<String, dynamic>?;
    final customer =
        r['customer'] as Map<String, dynamic>? ??
        (order != null ? order['customer'] : null) as Map<String, dynamic>? ??
        (offlineBill != null ? offlineBill['customer'] : null)
            as Map<String, dynamic>?;
    final customerName = (customer?['name'] ?? '').toString().trim();
    final createdRaw = r['created_at'];
    final when = _formatDate(createdRaw);
    final source = order != null
        ? context.l10n.orderHash(r['order_id'] ?? order['id'] ?? '—'.toString())
        : (offlineBill != null || r['offline_bill_id'] != null)
        ? _offlineBillSourceLabel(context, r, offlineBill)
        : context.l10n.rewardGrant;
    final itemCount = _parseInt(r['items_count'] ?? order?['items_count']);
    final grantId = _parseInt(r['id']);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: grantId <= 0
            ? null
            : () => context.push('/partner/rewards/$grantId'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.ptsPlusSource(
                        (r['points'] ?? 0).toString(),
                        source,
                      ),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    if (customerName.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        context.l10n.customerColon(customerName),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (shop != null &&
                            (shop['name']?.toString().isNotEmpty ?? false))
                          shop['name'].toString(),
                        if (itemCount > 0)
                          context.l10n.itemCountLabel(
                            itemCount,
                            itemCount == 1 ? '' : 's',
                          ),
                        if (grantedBy != null)
                          context.l10n.byName(grantedBy['name'].toString()),
                        if (when.isNotEmpty) when,
                      ].join(' · '),
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: muted),
            ],
          ),
        ),
      ),
    );
  }
}
