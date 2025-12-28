import 'dart:convert';
import 'package:flutter/material.dart';

class JsonTextField extends StatefulWidget {
  final String label;
  final String initialJson;
  final void Function(String) onChanged;
  const JsonTextField({super.key, required this.label, required this.initialJson, required this.onChanged});

  @override
  State<JsonTextField> createState() => _JsonTextFieldState();
}

class _JsonTextFieldState extends State<JsonTextField> {
  late final TextEditingController _c;
  String? _error;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: widget.initialJson);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _c,
      maxLines: 10,
      decoration: InputDecoration(
        labelText: widget.label,
        errorText: _error,
        hintText: '[{ "id":"area_size", "type":"number", "label":"Area (sq ft)", "required":true }]'
      ),
      onChanged: (v) {
        try {
          jsonDecode(v);
          _error = null;
          widget.onChanged(v);
        } catch (e) {
          _error = 'Invalid JSON: $e';
        }
        setState(() {});
      },
    );
  }
}
