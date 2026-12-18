import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/api_service.dart';

class ShopOwnerPeopleScreen extends StatefulWidget {
  const ShopOwnerPeopleScreen({super.key});

  @override
  State<ShopOwnerPeopleScreen> createState() => _ShopOwnerPeopleScreenState();
}

class _ShopOwnerPeopleScreenState extends State<ShopOwnerPeopleScreen>
    with SingleTickerProviderStateMixin {
  final ApiService _api = ApiService();
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  late final TabController _tabs;

  final Map<String, List<Map<String, dynamic>>> _users = {
    'customer': [],
    'partner': [],
  };
  final Map<String, bool> _loading = {'customer': true, 'partner': true};
  final Map<String, bool> _loadingMore = {'customer': false, 'partner': false};
  final Map<String, bool> _hasMore = {'customer': true, 'partner': true};
  final Map<String, int> _page = {'customer': 1, 'partner': 1};
  final Map<String, String?> _error = {'customer': null, 'partner': null};
  final Map<String, Set<int>> _selected = {
    'customer': <int>{},
    'partner': <int>{},
  };

  List<Map<String, dynamic>> _partnerTypes = [];
  int? _partnerTypeId;
  bool _sending = false;

  String get _kind => _tabs.index == 1 ? 'partner' : 'customer';

  Set<int> get _selectedNow => _selected[_kind]!;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _tabs.addListener(() {
      if (_tabs.indexIsChanging) return;
      if (_users[_kind]!.isEmpty && _error[_kind] == null) {
        _load();
      }
      setState(() {});
    });
    _loadMeta();
    _load();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _loadMeta() async {
    try {
      final meta = await _api.getShopPeopleMeta();
      final types = meta['partner_types'] as List<dynamic>? ?? [];
      if (!mounted) return;
      setState(() {
        _partnerTypes = types
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      });
    } catch (_) {}
  }

  Future<void> _load({bool append = false, String? kind}) async {
    final selected = kind ?? _kind;
    if (!mounted) return;
    if (_loadingMore[selected] == true && append) return;
    if (append && _hasMore[selected] != true) return;

    setState(() {
      if (!append) {
        _loading[selected] = true;
        _error[selected] = null;
        _page[selected] = 1;
        _users[selected] = [];
        _hasMore[selected] = true;
      } else {
        _loadingMore[selected] = true;
      }
    });

    try {
      final data = await _api.getShopPeople(
        kind: selected,
        q: _searchController.text,
        userTypeId: selected == 'partner' ? _partnerTypeId : null,
        page: _page[selected]!,
        perPage: 20,
      );
      final paginator = data['users'] as Map<String, dynamic>?;
      final list = (paginator?['data'] ?? data['users']) as List<dynamic>?;
      final mapped = (list ?? [])
          .map((e) => e as Map<String, dynamic>)
          .toList();
      final currentPage = (paginator?['current_page'] ?? 1) as int;
      final lastPage = (paginator?['last_page'] ?? 1) as int;

      if (!mounted) return;
      setState(() {
        _users[selected] = append ? [..._users[selected]!, ...mapped] : mapped;
        _hasMore[selected] = currentPage < lastPage;
        _page[selected] = append ? currentPage + 1 : 2;
        _loading[selected] = false;
        _loadingMore[selected] = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error[selected] = e.toString();
        _loading[selected] = false;
        _loadingMore[selected] = false;
      });
    }
  }

  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      _load(kind: 'customer');
      _load(kind: 'partner');
    });
  }

  Future<void> _openForm({String? kind, int? id}) async {
    final path = id == null
        ? '/owner/people/create?kind=${kind ?? _kind}'
        : '/owner/people/$id/edit';
    await context.push(path);
    if (mounted) {
      await _load(kind: 'customer');
      await _load(kind: 'partner');
    }
  }

  void _toggleSelected(int id) {
    setState(() {
      final set = _selectedNow;
      if (set.contains(id)) {
        set.remove(id);
      } else {
        set.add(id);
      }
    });
  }

  void _selectAllLoaded() {
    setState(() {
      for (final user in _users[_kind]!) {
        final id = user['id'];
        if (id is int) _selectedNow.add(id);
      }
    });
  }

  void _unselectAll() {
    setState(() => _selectedNow.clear());
  }

  Future<void> _sendBulkSms() async {
    final ids = _selectedNow.toList();
    if (ids.isEmpty) return;
    List<Map<String, dynamic>> templates = [];
    try {
      templates = await _api.getShopSmsTemplates(audience: _kind);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
      return;
    }
    if (!mounted) return;
    if (templates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No custom SMS templates. Ask admin to add one.'),
        ),
      );
      return;
    }

    int? templateId = templates.first['id'] as int?;
    final sent = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setDlg) {
            Map<String, dynamic>? selected;
            for (final t in templates) {
              if (t['id'] == templateId) selected = t;
            }
            return AlertDialog(
              title: Text(
                'Send SMS to ${ids.length} ${_kind == 'partner' ? 'partners' : 'customers'}',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: templateId,
                      decoration: const InputDecoration(
                        labelText: 'SMS template',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final t in templates)
                          DropdownMenuItem(
                            value: t['id'] as int,
                            child: Text((t['name'] ?? '').toString()),
                          ),
                      ],
                      onChanged: (v) => setDlg(() => templateId = v),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      (selected?['body'] ?? '').toString(),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: templateId == null
                      ? null
                      : () => Navigator.pop(dialogContext, true),
                  child: const Text('Send'),
                ),
              ],
            );
          },
        );
      },
    );
    if (sent != true || templateId == null || !mounted) return;

    setState(() => _sending = true);
    try {
      final result = await _api.sendShopBulkSms(
        kind: _kind,
        templateId: templateId!,
        userIds: ids,
        userTypeId: _kind == 'partner' ? _partnerTypeId : null,
      );
      if (!mounted) return;
      _unselectAll();
      final batch = result['batch'] as Map<String, dynamic>?;
      final sentCount = batch?['sent_count'] ?? 0;
      final failed = batch?['failed_count'] ?? 0;
      final skipped = batch?['skipped_count'] ?? 0;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sent $sentCount. Failed $failed. Skipped $skipped.'),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _typeLabel(Map<String, dynamic> user) {
    final types = user['user_types'];
    if (types is! List || types.isEmpty) return 'Customer';
    return types
        .whereType<Map>()
        .map((e) => (e['name'] ?? '').toString())
        .where((name) => name.isNotEmpty)
        .join(', ');
  }

  String _shopLabel(Map<String, dynamic> user) {
    final shops = user['shops'];
    if (shops is! List || shops.isEmpty) return '';
    return shops
        .whereType<Map>()
        .map((e) => (e['name'] ?? '').toString())
        .where((name) => name.isNotEmpty)
        .join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final selectedCount = _selectedNow.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers & Partners'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/home'),
        ),
        actions: [
          IconButton(
            tooltip: 'Bulk SMS history',
            icon: const Icon(Icons.history),
            onPressed: () => context.push('/owner/people/sms-history'),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Customers'),
            Tab(text: 'Partners'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(kind: _kind),
        tooltip: _kind == 'partner' ? 'Add partner' : 'Add customer',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Search name or mobile',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          if (_kind == 'partner')
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: DropdownButtonFormField<int?>(
                key: ValueKey(_partnerTypeId),
                initialValue: _partnerTypeId,
                decoration: const InputDecoration(
                  labelText: 'Type',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('All types'),
                  ),
                  ..._partnerTypes.map(
                    (t) => DropdownMenuItem<int?>(
                      value: t['id'] as int?,
                      child: Text((t['name'] ?? '').toString()),
                    ),
                  ),
                ],
                onChanged: (v) {
                  setState(() {
                    _partnerTypeId = v;
                    _selected['partner'] = <int>{};
                  });
                  _load(kind: 'partner');
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
            child: Row(
              children: [
                TextButton(
                  onPressed: _selectAllLoaded,
                  child: const Text('Select all'),
                ),
                TextButton(
                  onPressed: selectedCount == 0 ? null : _unselectAll,
                  child: const Text('Unselect all'),
                ),
                const Spacer(),
                Text(
                  '$selectedCount selected',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [_list('customer'), _list('partner')],
            ),
          ),
          if (selectedCount > 0)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _sending ? null : _sendBulkSms,
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.sms_outlined),
                    label: Text('Send SMS ($selectedCount)'),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _list(String kind) {
    if (_loading[kind] == true && _users[kind]!.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error[kind] != null && _users[kind]!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error[kind]!),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => _load(kind: kind),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (_users[kind]!.isEmpty) {
      return Center(
        child: Text(
          kind == 'partner' ? 'No partners yet.' : 'No customers yet.',
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(kind: kind),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.pixels >=
                  notification.metrics.maxScrollExtent - 80 &&
              _hasMore[kind] == true &&
              _loadingMore[kind] != true) {
            _load(append: true, kind: kind);
          }
          return false;
        },
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(8, 0, 16, 88),
          itemCount:
              _users[kind]!.length + (_loadingMore[kind] == true ? 1 : 0),
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            if (index >= _users[kind]!.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final user = _users[kind]![index];
            final id = user['id'] as int;
            final phone = (user['phone'] ?? '').toString();
            final shops = _shopLabel(user);
            final active = user['is_active'] != false;
            final checked = _selected[kind]!.contains(id);
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Checkbox(
                value: checked,
                onChanged: (_) => _toggleSelected(id),
              ),
              title: Text((user['name'] ?? '').toString()),
              subtitle: Text(
                [
                  if (phone.isNotEmpty) phone,
                  _typeLabel(user),
                  if (shops.isNotEmpty) shops,
                  if (!active) 'Inactive',
                ].join(' • '),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openForm(id: id),
              onLongPress: () => _toggleSelected(id),
            );
          },
        ),
      ),
    );
  }
}
