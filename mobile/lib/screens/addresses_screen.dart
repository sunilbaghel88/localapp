import 'package:flutter/material.dart';
import '../models/address.dart';
import '../services/api_service.dart';
import '../l10n/l10n.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  final ApiService _api = ApiService();
  List<Address> _addresses = [];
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
      final list = await _api.getAddresses();
      setState(() {
        _addresses = list;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _setDefault(Address a) async {
    try {
      await _api.setDefaultAddress(a.id);
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _delete(Address a) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.deleteAddressQ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await _api.deleteAddress(a.id);
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.addresses)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.addresses)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_error!),
              FilledButton(onPressed: _load, child: Text(context.l10n.retry)),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.addresses),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push<Address>(
                context,
                MaterialPageRoute(
                  builder: (context) => _AddEditAddressScreen(null),
                ),
              );
              if (result != null) await _load();
            },
          ),
        ],
      ),
      body: _addresses.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(context.l10n.noAddressesSaved),
                  FilledButton(
                    onPressed: () async {
                      final result = await Navigator.push<Address>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => _AddEditAddressScreen(null),
                        ),
                      );
                      if (result != null) await _load();
                    },
                    child: Text(context.l10n.addAddress),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _addresses.length,
              itemBuilder: (context, i) {
                final a = _addresses[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(a.name),
                    subtitle: Text(a.fullAddress),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!a.isDefault)
                          TextButton(
                            onPressed: () => _setDefault(a),
                            child: Text(context.l10n.setDefault),
                          ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _delete(a),
                        ),
                      ],
                    ),
                    leading: a.isDefault
                        ? const Icon(Icons.star, color: Colors.amber)
                        : null,
                  ),
                );
              },
            ),
    );
  }
}

class _AddEditAddressScreen extends StatefulWidget {
  final Address? address;

  const _AddEditAddressScreen(this.address);

  @override
  State<_AddEditAddressScreen> createState() => _AddEditAddressScreenState();
}

class _AddEditAddressScreenState extends State<_AddEditAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    if (a != null) {
      _name.text = a.name;
      _phone.text = a.phone ?? '';
      _address.text = a.fullAddress;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final api = ApiService();
      final data = {
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'address_line1': _address.text.trim(),
      };
      if (widget.address != null) {
        await api.updateAddress(widget.address!.id, data);
      } else {
        await api.createAddress(data);
      }
      if (mounted) {
        Navigator.pop(
          context,
          Address(
            id: widget.address?.id ?? 0,
            name: _name.text.trim(),
            phone: _phone.text.trim(),
            addressLine1: _address.text.trim(),
            city: '',
            state: '',
            country: '',
            postalCode: '',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.address == null
              ? context.l10n.newAddress
              : context.l10n.editAddress,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: InputDecoration(labelText: context.l10n.name),
              textCapitalization: TextCapitalization.words,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? context.l10n.required
                  : null,
            ),
            TextFormField(
              controller: _phone,
              decoration: InputDecoration(labelText: context.l10n.mobile),
              keyboardType: TextInputType.phone,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? context.l10n.required
                  : null,
            ),
            TextFormField(
              controller: _address,
              decoration: InputDecoration(labelText: context.l10n.address),
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? context.l10n.required
                  : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
