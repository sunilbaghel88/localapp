import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../models/offline_bill.dart';
import '../services/api_service.dart';

class ShopOwnerOfflineBillDetailScreen extends StatefulWidget {
  final int billId;

  const ShopOwnerOfflineBillDetailScreen({super.key, required this.billId});

  @override
  State<ShopOwnerOfflineBillDetailScreen> createState() =>
      _ShopOwnerOfflineBillDetailScreenState();
}

class _ShopOwnerOfflineBillDetailScreenState
    extends State<ShopOwnerOfflineBillDetailScreen> {
  final ApiService _api = ApiService();
  OfflineBill? _bill;
  bool _loading = true;
  bool _sendingReminder = false;
  String? _error;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final bill = await _api.getOfflineBill(widget.billId);
      if (!mounted) return;
      setState(() {
        _bill = bill;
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
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _sendReminder() async {
    final bill = _bill;
    if (bill == null) return;
    final due = bill.closingBalance ?? 0;
    if (due <= 0) return;

    final money = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    final name = bill.customerName ?? 'this customer';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Send reminder SMS?'),
        content: Text(
          'Send a dues reminder to $name for ${money.format(due)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Send SMS'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _sendingReminder = true);
    try {
      final result = await _api.remindOfflineBillDues(
        shopId: bill.shopId,
        customerId: bill.customerId,
      );
      if (!mounted) return;
      final message = result['message']?.toString().trim();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            (message != null && message.isNotEmpty)
                ? message
                : 'Reminder SMS sent.',
          ),
        ),
      );
    } on DioException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_apiError(e))));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _sendingReminder = false);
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
      if (data['message'] != null) return data['message'].toString();
    }
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    return e.message ?? 'Request failed';
  }

  Future<void> _showAssignRewardsDialog() async {
    final bill = _bill;
    if (bill == null || !bill.canAssignRewards) return;

    final updated = await showDialog<OfflineBill>(
      context: context,
      builder: (ctx) => _AssignOfflineBillRewardsDialog(api: _api, bill: bill),
    );
    if (!mounted || updated == null) return;
    setState(() => _bill = updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Partner and reward points saved.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bill = _bill;
    final money = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          bill?.orderNumberLabel != null
              ? 'Order #${bill!.orderNumberLabel}'
              : 'Offline bill',
        ),
      ),
      body: _loading && bill == null
          ? const Center(child: CircularProgressIndicator())
          : _error != null && bill == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_error!, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: _load, child: const Text('Retry')),
                ],
              ),
            )
          : bill == null
          ? const Center(child: Text('Not found'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (bill.fullImageUrl != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: bill.fullImageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => const SizedBox(
                        height: 180,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (_, _, _) => const SizedBox(
                        height: 180,
                        child: Center(
                          child: Icon(Icons.broken_image_outlined, size: 48),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (bill.orderNumberLabel != null)
                          _row('Order number', bill.orderNumberLabel!),
                        _row('Type', bill.typeLabel),
                        if (bill.paymentModeLabel != null)
                          _row('Mode', bill.paymentModeLabel!),
                        _row('Shop', bill.shopName ?? '—'),
                        _row('Customer', bill.customerName ?? '—'),
                        if ((bill.customerPhone ?? '').isNotEmpty)
                          _row('Customer mobile', bill.customerPhone!),
                        _row('Partner', bill.partnerName ?? '—'),
                        if (bill.type == 'credit')
                          _row('Reward points', '${bill.rewardPoints}'),
                        if (bill.canAssignRewards) ...[
                          const SizedBox(height: 4),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _showAssignRewardsDialog,
                              icon: const Icon(Icons.person_add_alt_1_outlined),
                              label: Text(
                                bill.partnerId == null && bill.rewardPoints < 1
                                    ? 'Assign partner & reward points'
                                    : bill.partnerId == null
                                    ? 'Assign partner'
                                    : 'Assign reward points',
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        _row('Amount', money.format(bill.amount)),
                        if (bill.closingBalance != null)
                          _row(
                            'Closing balance',
                            money.format(bill.closingBalance),
                          ),
                        if ((bill.remarks ?? '').trim().isNotEmpty)
                          _row('Remarks', bill.remarks!.trim()),
                        if (bill.createdAt != null)
                          _row(
                            'Date',
                            dateFormat.format(bill.createdAt!.toLocal()),
                          ),
                        if ((bill.closingBalance ?? 0) > 0) ...[
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _sendingReminder
                                  ? null
                                  : _sendReminder,
                              icon: _sendingReminder
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.sms_outlined),
                              label: const Text('Send dues reminder'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 2),
          Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _AssignOfflineBillRewardsDialog extends StatefulWidget {
  final ApiService api;
  final OfflineBill bill;

  const _AssignOfflineBillRewardsDialog({
    required this.api,
    required this.bill,
  });

  @override
  State<_AssignOfflineBillRewardsDialog> createState() =>
      _AssignOfflineBillRewardsDialogState();
}

class _AssignOfflineBillRewardsDialogState
    extends State<_AssignOfflineBillRewardsDialog> {
  late final TextEditingController _partnerSearchController;
  late final TextEditingController _pointsController;
  late final bool _partnerLocked;
  late final bool _pointsLocked;

  List<Map<String, dynamic>> _partners = [];
  List<Map<String, dynamic>> _partnerResults = [];
  int? _partnerId;
  String? _partnerLabel;
  bool _loadingPartners = true;
  bool _partnersError = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final bill = widget.bill;
    _partnerLocked = bill.partnerId != null;
    _pointsLocked = bill.rewardPoints > 0;
    _partnerId = bill.partnerId;
    _partnerLabel = bill.partnerName;
    _partnerSearchController = TextEditingController(
      text: _partnerLocked ? (bill.partnerName ?? '') : '',
    );
    _pointsController = TextEditingController(
      text: _pointsLocked ? '${bill.rewardPoints}' : '',
    );
    _loadPartners();
  }

  @override
  void dispose() {
    _partnerSearchController.dispose();
    _pointsController.dispose();
    super.dispose();
  }

  Future<void> _loadPartners({int? preferPartnerId}) async {
    setState(() {
      _loadingPartners = true;
      _partnersError = false;
    });
    try {
      final rows = await widget.api.getShopOrderPartners(widget.bill.shopId);
      if (!mounted) return;
      Map<String, dynamic>? match;
      final want = preferPartnerId ?? _partnerId;
      if (want != null) {
        for (final e in rows) {
          if (e['id'] == want ||
              (e['id'] is num && (e['id'] as num).toInt() == want)) {
            match = e;
            break;
          }
        }
      }
      setState(() {
        _partners = rows;
        _loadingPartners = false;
        _partnerResults = [];
        if (match != null) {
          _partnerId = want;
          _partnerLabel = match['label'] as String? ?? match['name'] as String?;
          _partnerSearchController.text = _partnerLabel ?? '';
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _partners = [];
        _loadingPartners = false;
        _partnersError = true;
      });
    }
  }

  void _onPartnerQueryChanged(String q) {
    if (_partnerLocked) return;
    final trimmed = q.trim().toLowerCase();
    if (trimmed.isEmpty) {
      setState(() {
        _partnerId = null;
        _partnerLabel = null;
        _partnerResults = [];
      });
      return;
    }
    setState(() {
      _partnerId = null;
      _partnerLabel = null;
      _partnerResults = _partners.where((e) {
        final label = (e['label'] as String? ?? '').toLowerCase();
        final name = (e['name'] as String? ?? '').toLowerCase();
        final phone = (e['phone'] as String? ?? '').toLowerCase();
        final email = (e['email'] as String? ?? '').toLowerCase();
        return label.contains(trimmed) ||
            name.contains(trimmed) ||
            phone.contains(trimmed) ||
            email.contains(trimmed);
      }).toList();
    });
  }

  void _selectPartner(Map<String, dynamic> row) {
    setState(() {
      _partnerId = row['id'] is int
          ? row['id'] as int
          : (row['id'] as num).toInt();
      _partnerLabel = row['label'] as String? ?? row['name'] as String?;
      _partnerSearchController.text = _partnerLabel ?? '';
      _partnerResults = [];
    });
  }

  String _apiError(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['errors'] is Map) {
      final errs = data['errors'] as Map;
      for (final v in errs.values) {
        if (v is List && v.isNotEmpty) return v.first.toString();
        if (v != null) return v.toString();
      }
      if (data['message'] != null) return data['message'].toString();
    }
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    return e.message ?? 'Request failed';
  }

  Future<void> _showAddPartner() async {
    final name = TextEditingController();
    final phone = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (addContext) {
        var adding = false;
        return StatefulBuilder(
          builder: (addCtx, setAdd) {
            Future<void> savePartner() async {
              if (adding) return;
              final n = name.text.trim();
              final mobile = phone.text.trim();
              if (n.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Name is required.')),
                );
                return;
              }
              if (mobile.length != 10) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Enter a 10-digit mobile number.'),
                  ),
                );
                return;
              }
              setAdd(() => adding = true);
              try {
                final row = await widget.api.createShopOrderPartner(
                  shopId: widget.bill.shopId,
                  name: n,
                  phone: mobile,
                );
                final idVal = row['id'];
                final newId = idVal is int ? idVal : (idVal as num).toInt();
                if (!addContext.mounted) return;
                Navigator.of(addContext).pop();
                await _loadPartners(preferPartnerId: newId);
              } on DioException catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(_apiError(e))));
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('$e')));
                }
              } finally {
                if (addCtx.mounted) setAdd(() => adding = false);
              }
            }

            return AlertDialog(
              title: const Text('Add new partner'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: name,
                      enabled: !adding,
                      decoration: const InputDecoration(
                        labelText: 'Name *',
                        border: OutlineInputBorder(),
                      ),
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phone,
                      enabled: !adding,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Mobile *',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => savePartner(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: adding
                      ? null
                      : () => Navigator.of(addContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: adding ? null : savePartner,
                  child: adding
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      name.dispose();
      phone.dispose();
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final partnerId = _partnerId;
    if (partnerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select a partner to grant reward points.'),
        ),
      );
      return;
    }
    final points = int.tryParse(_pointsController.text.trim()) ?? 0;
    if (points < 1) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter reward points.')));
      return;
    }
    setState(() => _saving = true);
    try {
      final updated = await widget.api.assignOfflineBillRewards(
        billId: widget.bill.id,
        partnerId: partnerId,
        rewardPoints: points,
      );
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } on DioException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_apiError(e))));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Assign partner & points'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: MediaQuery.sizeOf(context).width < 560
              ? double.maxFinite
              : 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Partner *',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (!_partnerLocked)
                    TextButton.icon(
                      onPressed: _saving ? null : _showAddPartner,
                      icon: const Icon(
                        Icons.person_add_alt_1_outlined,
                        size: 20,
                      ),
                      label: const Text('Add new'),
                    ),
                ],
              ),
              if (_loadingPartners)
                const LinearProgressIndicator()
              else if (_partnersError)
                TextButton(
                  onPressed: () => _loadPartners(),
                  child: const Text('Could not load partners. Retry'),
                )
              else ...[
                TextField(
                  controller: _partnerSearchController,
                  enabled: !_partnerLocked && !_saving,
                  decoration: InputDecoration(
                    hintText: _partnerLocked
                        ? (_partnerLabel ?? 'Selected partner')
                        : 'Search partner name or phone…',
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: _onPartnerQueryChanged,
                ),
                if (_partnerId != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Selected: ${_partnerLabel ?? ''}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                if (_partnerResults.isNotEmpty)
                  Card(
                    margin: const EdgeInsets.only(top: 8),
                    child: Column(
                      children: _partnerResults.map((row) {
                        return ListTile(
                          title: Text(
                            row['label'] as String? ??
                                row['name'] as String? ??
                                '',
                          ),
                          onTap: () => _selectPartner(row),
                        );
                      }).toList(),
                    ),
                  ),
              ],
              const SizedBox(height: 16),
              TextField(
                controller: _pointsController,
                enabled: !_pointsLocked && !_saving,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Reward points *',
                  border: OutlineInputBorder(),
                  helperText: 'Granted to the selected partner',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}
