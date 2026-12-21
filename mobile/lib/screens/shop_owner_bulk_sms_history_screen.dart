import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../services/api_service.dart';
import '../l10n/l10n.dart';

class ShopOwnerBulkSmsHistoryScreen extends StatefulWidget {
  const ShopOwnerBulkSmsHistoryScreen({super.key});

  @override
  State<ShopOwnerBulkSmsHistoryScreen> createState() =>
      _ShopOwnerBulkSmsHistoryScreenState();
}

class _ShopOwnerBulkSmsHistoryScreenState
    extends State<ShopOwnerBulkSmsHistoryScreen> {
  final ApiService _api = ApiService();
  final DateFormat _date = DateFormat('dd MMM yyyy, hh:mm a');

  List<Map<String, dynamic>> _batches = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 1;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool append = false}) async {
    if (_loadingMore && append) return;
    if (append && !_hasMore) return;
    setState(() {
      if (!append) {
        _loading = true;
        _error = null;
        _page = 1;
        _batches = [];
        _hasMore = true;
      } else {
        _loadingMore = true;
      }
    });
    try {
      final data = await _api.getShopBulkSmsHistory(page: _page, perPage: 20);
      final paginator = data['batches'] as Map<String, dynamic>?;
      final list = (paginator?['data'] ?? data['batches']) as List<dynamic>?;
      final mapped = (list ?? [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      final current = (paginator?['current_page'] ?? 1) as int;
      final last = (paginator?['last_page'] ?? 1) as int;
      if (!mounted) return;
      setState(() {
        _batches = append ? [..._batches, ...mapped] : mapped;
        _hasMore = current < last;
        _page = append ? current + 1 : 2;
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.bulkSmsHistoryTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/owner/people');
            }
          },
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading && _batches.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _batches.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => _load(),
              child: Text(context.l10n.retry),
            ),
          ],
        ),
      );
    }
    if (_batches.isEmpty) {
      return Center(child: Text(context.l10n.noBulkSmsYet));
    }
    return RefreshIndicator(
      onRefresh: () => _load(),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.pixels >= n.metrics.maxScrollExtent - 80 &&
              _hasMore &&
              !_loadingMore) {
            _load(append: true);
          }
          return false;
        },
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: _batches.length + (_loadingMore ? 1 : 0),
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) {
            if (i >= _batches.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final batch = _batches[i];
            final created = DateTime.tryParse(
              (batch['created_at'] ?? '').toString(),
            );
            final audience = (batch['audience'] ?? '').toString();
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                (batch['template_name'] ?? context.l10n.sms).toString(),
              ),
              subtitle: Text(
                [
                  audience == 'partner'
                      ? context.l10n.partners
                      : context.l10n.customers,
                  if (created != null) _date.format(created.toLocal()),
                  context.l10n.sentFailedSkippedDot(
                    (batch['sent_count'] as num?)?.toInt() ?? 0,
                    (batch['failed_count'] as num?)?.toInt() ?? 0,
                    (batch['skipped_count'] as num?)?.toInt() ?? 0,
                  ),
                ].join('\n'),
              ),
              isThreeLine: true,
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  context.push('/owner/people/sms-history/${batch['id']}'),
            );
          },
        ),
      ),
    );
  }
}

class ShopOwnerBulkSmsBatchScreen extends StatefulWidget {
  const ShopOwnerBulkSmsBatchScreen({super.key, required this.batchId});

  final int batchId;

  @override
  State<ShopOwnerBulkSmsBatchScreen> createState() =>
      _ShopOwnerBulkSmsBatchScreenState();
}

class _ShopOwnerBulkSmsBatchScreenState
    extends State<ShopOwnerBulkSmsBatchScreen> {
  final ApiService _api = ApiService();
  Map<String, dynamic>? _batch;
  bool _loading = true;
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
      final batch = await _api.getShopBulkSmsBatch(widget.batchId);
      if (!mounted) return;
      setState(() {
        _batch = batch;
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
    final batch = _batch;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.smsDetails)),
      body: _loading && batch == null
          ? const Center(child: CircularProgressIndicator())
          : _error != null && batch == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_error!, textAlign: TextAlign.center),
                  FilledButton(
                    onPressed: _load,
                    child: Text(context.l10n.retry),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  (batch?['template_name'] ?? context.l10n.sms).toString(),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text((batch?['message'] ?? '').toString()),
                const SizedBox(height: 12),
                Text(
                  context.l10n.sentFailedSkippedDot(
                    (batch?['sent_count'] as num?)?.toInt() ?? 0,
                    (batch?['failed_count'] as num?)?.toInt() ?? 0,
                    (batch?['skipped_count'] as num?)?.toInt() ?? 0,
                  ),
                ),
                const Divider(height: 32),
                Text(
                  context.l10n.recipients,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                ...((batch?['recipients'] as List?) ?? []).whereType<Map>().map(
                  (row) {
                    final status = (row['status'] ?? '').toString();
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text((row['name'] ?? '').toString()),
                      subtitle: Text(
                        [
                          (row['phone'] ?? '').toString(),
                          status,
                          if ((row['error'] ?? '').toString().isNotEmpty)
                            row['error'].toString(),
                        ].where((s) => s.toString().isNotEmpty).join(' • '),
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }
}
