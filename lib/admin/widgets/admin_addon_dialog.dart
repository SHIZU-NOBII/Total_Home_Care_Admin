import 'package:flutter/material.dart';

class AdminAddonDialog extends StatefulWidget {
  final Map<String, dynamic>? row; // null => create
  final int serviceId;
  final Future<int> Function(Map<String, dynamic> payload) onSave;

  const AdminAddonDialog({
    super.key,
    required this.row,
    required this.serviceId,
    required this.onSave,
  });

  @override
  State<AdminAddonDialog> createState() => _AdminAddonDialogState();
}

class _AdminAddonDialogState extends State<AdminAddonDialog> {
  final _form = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  bool _isActive = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final row = widget.row;
    if (row != null) {
      _nameCtrl.text = (row['name'] as String?) ?? '';
      _descCtrl.text = (row['description'] as String?) ?? '';
      _priceCtrl.text = (row['price']?.toString()) ?? '';
      _isActive = (row['is_active'] as bool?) ?? true;
    } else {
      _isActive = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.row == null ? 'Add add-on' : 'Edit add-on'),
      content: Form(
        key: _form,
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descCtrl,
                maxLength: 250,
                decoration: const InputDecoration(labelText: 'Description (optional)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price', border: OutlineInputBorder()),
                validator: (v) {
                  final t = v?.trim() ?? '';
                  final n = num.tryParse(t);
                  if (n == null || n <= 0) return 'Enter a number > 0';
                  return null;
                },
              ),
              const SizedBox(height: 4),
              SwitchListTile(
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
                title: const Text('Active'),
                dense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(
          onPressed: _saving
              ? null
              : () async {
                  if (!_form.currentState!.validate()) return;
                  setState(() => _saving = true);
                  try {
                    final priceNum = num.tryParse(_priceCtrl.text.trim())!;
                    final payload = <String, dynamic>{
                      if (widget.row?['id'] != null) 'id': widget.row!['id'],
                      'service_id': widget.serviceId,
                      'name': _nameCtrl.text.trim(),
                      'description': _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
                      'price': priceNum,
                      'is_active': _isActive,
                    };
                    await widget.onSave(payload);
                    if (!mounted) return;
                    Navigator.pop(context, true);
                  } finally {
                    if (mounted) setState(() => _saving = false);
                  }
                },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
