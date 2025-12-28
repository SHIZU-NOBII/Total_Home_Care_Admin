import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import '../../models/option_field.dart';

typedef OptionsChanged = void Function(List<Map<String,dynamic>> jsonList);

class OptionBuilder extends StatefulWidget {
  final dynamic initial; // String | List | null
  final OptionsChanged onChanged;
  const OptionBuilder({super.key, required this.initial, required this.onChanged});

  @override
  State<OptionBuilder> createState() => _OptionBuilderState();
}

class _OptionBuilderState extends State<OptionBuilder> {
  final _fields = <OptionField>[];

  @override
  void initState() {
    super.initState();
    _fields.addAll(OptionField.parseInitial(widget.initial));
    WidgetsBinding.instance.addPostFrameCallback((_) => _emit());
  }

  void _emit() => widget.onChanged(_fields.map((e)=>e.toJson()).toList());

  String _toSnake(String v) =>
      v.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_|_$'), '');

  bool _idExists(String id, [OptionField? self]) =>
      _fields.any((f)=>f != self && f.id == id);

  void _addField() {
    final base = 'field_${_fields.length + 1}';
    var id = base;
    var i = 2;
    while (_idExists(id)) { id = '${base}_$i'; i++; }
    setState(() {
      _fields.add(OptionField(
        id: id,
        label: 'Field ${_fields.length + 1}',
        type: OptionType.text,
      ));
      // emit inside setState to avoid extra inherited lookups
      _emit();
    });
  }

  void _removeField(int i) {
    setState(() {
      _fields.removeAt(i);
      _emit();
    });
  }

  void _moveUp(int i) {
    if (i == 0) return;
    setState(() {
      final x = _fields.removeAt(i);
      _fields.insert(i-1, x);
      _emit();
    });
  }

  void _moveDown(int i) {
    if (i >= _fields.length - 1) return;
    setState(() {
      final x = _fields.removeAt(i);
      _fields.insert(i+1, x);
      _emit();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Text('Options form (no JSON)')
            , const Spacer(),
            ElevatedButton.icon(
              onPressed: _addField,
              icon: const Icon(Icons.add),
              label: const Text('Add field'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_fields.isEmpty) const Align(alignment: Alignment.centerLeft, child: Text('No fields yet')),
        ..._fields.mapIndexed((i, f) => _FieldCard(
          field: f,
          onChanged: (nf) { setState(() { _fields[i] = nf; _emit(); }); },
          onDelete: () => _removeField(i),
          onUp: () => _moveUp(i),
          onDown: () => _moveDown(i),
          validateId: (id) => !_idExists(id, f),
          toSnake: _toSnake,
        )),
      ],
    );
  }
}

class _FieldCard extends StatefulWidget {
  final OptionField field;
  final ValueChanged<OptionField> onChanged;
  final VoidCallback onDelete;
  final VoidCallback onUp;
  final VoidCallback onDown;
  final bool Function(String id) validateId;
  final String Function(String) toSnake;

  const _FieldCard({
    required this.field,
    required this.onChanged,
    required this.onDelete,
    required this.onUp,
    required this.onDown,
    required this.validateId,
    required this.toSnake,
  });

  @override
  State<_FieldCard> createState() => _FieldCardState();
}

class _FieldCardState extends State<_FieldCard> {
  late final _idCtrl = TextEditingController(text: widget.field.id);
  late final _labelCtrl = TextEditingController(text: widget.field.label);
  late final _minCtrl = TextEditingController(text: widget.field.min?.toString() ?? '');
  late final _maxCtrl = TextEditingController(text: widget.field.max?.toString() ?? '');
  late final _maxLenCtrl = TextEditingController(text: widget.field.maxLength?.toString() ?? '');
  late List<String> _options = List.of(widget.field.options ?? []);
  late OptionType _type = widget.field.type;
  late bool _required = widget.field.required;

  void _push() {
    widget.onChanged(OptionField(
      id: _idCtrl.text,
      label: _labelCtrl.text,
      type: _type,
      required: _required,
      min: _minCtrl.text.isEmpty ? null : num.tryParse(_minCtrl.text),
      max: _maxCtrl.text.isEmpty ? null : num.tryParse(_maxCtrl.text),
      maxLength: _maxLenCtrl.text.isEmpty ? null : int.tryParse(_maxLenCtrl.text),
      options: (_type == OptionType.select || _type == OptionType.multi_select) ? _options : null,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final showNum = _type == OptionType.number;
    final showTextArea = _type == OptionType.textarea;
    final showOpts = _type == OptionType.select || _type == OptionType.multi_select;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(children: [
              IconButton(onPressed: widget.onUp, icon: const Icon(Icons.arrow_upward)),
              IconButton(onPressed: widget.onDown, icon: const Icon(Icons.arrow_downward)),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: _labelCtrl,
                  decoration: const InputDecoration(labelText: 'Label'),
                  onChanged: (_) {
                    if (_idCtrl.text.trim().isEmpty) {
                      _idCtrl.text = widget.toSnake(_labelCtrl.text);
                    }
                    _push();
                  },
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 180,
                child: DropdownButtonFormField<OptionType>(
                  value: _type,
                  items: const [
                    DropdownMenuItem(value: OptionType.text, child: Text('text')),
                    DropdownMenuItem(value: OptionType.textarea, child: Text('textarea')),
                    DropdownMenuItem(value: OptionType.number, child: Text('number')),
                    DropdownMenuItem(value: OptionType.select, child: Text('select')),
                    DropdownMenuItem(value: OptionType.multi_select, child: Text('multi_select')),
                    DropdownMenuItem(value: OptionType.boolean, child: Text('boolean')),
                  ],
                  onChanged: (v) { setState(()=>_type = v ?? OptionType.text); _push(); },
                  decoration: const InputDecoration(labelText: 'Type'),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 180,
                child: TextFormField(
                  controller: _idCtrl,
                  decoration: const InputDecoration(labelText: 'Field ID (snake_case)'),
                  onChanged: (_) => _push(),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 160,
                child: SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Required'),
                  value: _required,
                  onChanged: (v) { setState(()=>_required = v); _push(); },
                ),
              ),
              IconButton(onPressed: widget.onDelete, icon: const Icon(Icons.delete_outline), color: Colors.red),
            ]),
            if (showNum) Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _minCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Min'),
                  onChanged: (_) => _push(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _maxCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Max'),
                  onChanged: (_) => _push(),
                ),
              ),
            ]),
            if (showTextArea) Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _maxLenCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Max length'),
                  onChanged: (_) => _push(),
                ),
              ),
            ]),
            if (showOpts) Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                const Text('Options'),
                const SizedBox(height: 4),
                ..._options.mapIndexed((i, v) => Row(children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: v,
                      decoration: const InputDecoration(hintText: 'Option value'),
                      onChanged: (nv) { setState(()=>_options[i] = nv); _push(); },
                    ),
                  ),
                  IconButton(onPressed: (){
                    setState(()=>_options.removeAt(i)); _push();
                  }, icon: const Icon(Icons.close)),
                ])),
                TextButton.icon(
                  onPressed: () { setState(()=>_options.add('')); _push(); },
                  icon: const Icon(Icons.add),
                  label: const Text('Add option'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
