import 'package:flutter/material.dart';

class AdminBulkAddonsDialog extends StatefulWidget {
  final int serviceId;
  final Future<void> Function(List<Map<String, dynamic>> payloads) onSaveBulk;

  const AdminBulkAddonsDialog({
    super.key,
    required this.serviceId,
    required this.onSaveBulk,
  });

  @override
  State<AdminBulkAddonsDialog> createState() => _AdminBulkAddonsDialogState();
}

class _AdminBulkAddonsDialogState extends State<AdminBulkAddonsDialog> {
  final _form = GlobalKey<FormState>();
  bool _saving = false;

  final List<_AddonRow> _rows = [
    _AddonRow(),
  ];

  void _addRow() {
    setState(() => _rows.add(_AddonRow()));
  }

  void _removeRow(int index) {
    if (_rows.length == 1) return;
    setState(() => _rows.removeAt(index));
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  String? _validateName(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    return null;
  }

  String? _validatePrice(String? v) {
    final t = v?.trim() ?? '';
    final n = num.tryParse(t);
    if (n == null || n <= 0) return 'Enter a number > 0';
    return null;
  }

  Future<void> _onSave() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final payloads = _rows.map((r) {
        final name = r.name.text.trim();
        final price = num.parse(r.price.text.trim());
        return <String, dynamic>{
          'service_id': widget.serviceId,
          'name': name,
          'price': price,
          'is_active': r.isActive,
        };
      }).toList();
      await widget.onSaveBulk(payloads);
      if (!mounted) return;
      Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Bulk add-ons'),
      content: Form(
        key: _form,
        child: SizedBox(
          width: 560,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ..._rows.asMap().entries.map((entry) {
                final i = entry.key;
                final r = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name
                      Expanded(
                        flex: 4,
                        child: TextFormField(
                          controller: r.name,
                          decoration: const InputDecoration(
                            labelText: 'Name',
                            border: OutlineInputBorder(),
                          ),
                          validator: _validateName,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Price
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: r.price,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Price',
                            border: OutlineInputBorder(),
                          ),
                          validator: _validatePrice,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Active
                      Column(
                        children: [
                          const SizedBox(height: 6),
                          Switch(
                            value: r.isActive,
                            onChanged: (v) => setState(() => r.isActive = v),
                          ),
                          const Text('Active', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                      const SizedBox(width: 8),
                      // Remove
                      IconButton(
                        tooltip: 'Remove row',
                        onPressed: _rows.length == 1 ? null : () => _removeRow(i),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                    ],
                  ),
                );
              }),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: _saving ? null : _addRow,
                  icon: const Icon(Icons.add),
                  label: const Text('Add row'),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _onSave,
          child: Text('Save ${_rows.length} add-ons'),
        ),
      ],
    );
  }
}

class _AddonRow {
  final name = TextEditingController();
  final price = TextEditingController();
  bool isActive = true;

  void dispose() {
    name.dispose();
    price.dispose();
  }
}
