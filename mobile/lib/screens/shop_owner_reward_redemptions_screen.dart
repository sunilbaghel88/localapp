import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../l10n/l10n.dart';

class ShopOwnerRewardRedemptionsScreen extends StatefulWidget {
  const ShopOwnerRewardRedemptionsScreen({super.key});

  @override
  State<ShopOwnerRewardRedemptionsScreen> createState() =>
      _ShopOwnerRewardRedemptionsScreenState();
}

class _ShopOwnerRewardRedemptionsScreenState
    extends State<ShopOwnerRewardRedemptionsScreen> {
  final ApiService _api = ApiService();
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;
  bool _processing = false;
  String _statusFilter = 'pending';
  String? _error;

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
      final json = await _api.getShopRewardRedemptions(
        status: _statusFilter,
        perPage: 50,
      );
      if (!mounted) return;
      setState(() {
        _rows = (json['data'] as List<dynamic>? ?? [])
            .map((e) => e as Map<String, dynamic>)
            .toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  int _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '') ?? 0;
  }

  Future<void> _approve(int requestId) async {
    setState(() => _processing = true);
    try {
      final data = await _api.approveShopRewardRedemption(requestId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text((data['message'] ?? context.l10n.approved).toString()),
        ),
      );
      await _load();
    } on DioException catch (e) {
      if (!mounted) return;
      final msg = (e.response?.data is Map<String, dynamic>)
          ? ((e.response?.data['message'] ?? e.message)?.toString() ??
                context.l10n.approveFailed)
          : (e.message ?? context.l10n.approveFailed);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Future<void> _reject(int requestId) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.rejectRequest),
        content: TextField(
          controller: controller,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: context.l10n.reason,
            hintText: context.l10n.enterRejectionReason,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(context.l10n.reject),
          ),
        ],
      ),
    );

    if (!mounted || reason == null || reason.isEmpty) return;

    setState(() => _processing = true);
    try {
      final data = await _api.rejectShopRewardRedemption(
        requestId,
        reason: reason,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text((data['message'] ?? context.l10n.rejected).toString()),
        ),
      );
      await _load();
    } on DioException catch (e) {
      if (!mounted) return;
      final msg = (e.response?.data is Map<String, dynamic>)
          ? ((e.response?.data['message'] ?? e.message)?.toString() ??
                context.l10n.rejectFailed)
          : (e.message ?? context.l10n.rejectFailed);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.rewardRedemptions)),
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
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'pending',
                        label: Text(context.l10n.pending),
                      ),
                      ButtonSegment(
                        value: 'approved',
                        label: Text(context.l10n.approved),
                      ),
                      ButtonSegment(
                        value: 'rejected',
                        label: Text(context.l10n.rejected),
                      ),
                    ],
                    selected: {_statusFilter},
                    onSelectionChanged: (set) {
                      final value = set.first;
                      setState(() => _statusFilter = value);
                      _load();
                    },
                  ),
                  const SizedBox(height: 12),
                  if (_rows.isEmpty)
                    Card(
                      child: ListTile(
                        title: Text(context.l10n.noRequestsFound),
                      ),
                    )
                  else
                    ..._rows.map((r) {
                      final user = r['user'] as Map<String, dynamic>?;
                      final shop = r['shop'] as Map<String, dynamic>?;
                      final status = (r['status'] ?? '').toString();
                      final requestId = _parseInt(r['id']);
                      final subtitleParts = <String>[
                        if (shop != null &&
                            (shop['name']?.toString().isNotEmpty ?? false))
                          shop['name'].toString(),
                        context.l10n.ptsCount(
                          _parseInt(r['requested_points']).toString(),
                        ),
                        (r['redemption_type'] ?? '').toString().toUpperCase(),
                      ];
                      if ((r['note']?.toString() ?? '').trim().isNotEmpty) {
                        subtitleParts.add(r['note'].toString().trim());
                      }
                      if ((r['rejection_reason']?.toString() ?? '')
                          .trim()
                          .isNotEmpty) {
                        subtitleParts.add(
                          context.l10n.reasonColon(
                            r['rejection_reason'].toString(),
                          ),
                        );
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?['name']?.toString() ??
                                    context.l10n.electrician,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(subtitleParts.join(' · ')),
                              const SizedBox(height: 10),
                              if (status == 'pending')
                                Row(
                                  children: [
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed: _processing
                                            ? null
                                            : () => _approve(requestId),
                                        icon: const Icon(
                                          Icons.check_circle_outline,
                                        ),
                                        label: Text(context.l10n.approve),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: _processing
                                            ? null
                                            : () => _reject(requestId),
                                        icon: const Icon(Icons.cancel_outlined),
                                        label: Text(context.l10n.reject),
                                      ),
                                    ),
                                  ],
                                )
                              else
                                Text(
                                  context.l10n.statusColon(
                                    '${status[0].toUpperCase()}${status.substring(1)}',
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}
