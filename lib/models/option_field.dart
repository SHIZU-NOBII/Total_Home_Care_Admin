import 'dart:convert';

enum OptionType { text, textarea, number, select, multi_select, boolean }

OptionType optionTypeFrom(String v) {
  switch (v) {
    case 'textarea': return OptionType.textarea;
    case 'number': return OptionType.number;
    case 'select': return OptionType.select;
    case 'multi_select': return OptionType.multi_select;
    case 'boolean': return OptionType.boolean;
    default: return OptionType.text;
  }
}
String optionTypeTo(OptionType t) {
  switch (t) {
    case OptionType.textarea: return 'textarea';
    case OptionType.number: return 'number';
    case OptionType.select: return 'select';
    case OptionType.multi_select: return 'multi_select';
    case OptionType.boolean: return 'boolean';
    default: return 'text';
  }
}

class OptionField {
  String id;
  String label;
  OptionType type;
  bool required;
  num? min;
  num? max;
  int? maxLength;
  List<String>? options; // only for select/multi_select

  OptionField({
    required this.id,
    required this.label,
    required this.type,
    this.required = false,
    this.min,
    this.max,
    this.maxLength,
    this.options,
  });

  Map<String,dynamic> toJson() => {
    'id': id,
    'label': label,
    'type': optionTypeTo(type),
    'required': required,
    if (min != null) 'min': min,
    if (max != null) 'max': max,
    if (maxLength != null) 'maxLength': maxLength, // for textarea
    if (options != null) 'options': options,
  };

  static OptionField fromJson(Map<String,dynamic> m) => OptionField(
    id: (m['id'] ?? '').toString(),
    label: (m['label'] ?? '').toString(),
    type: optionTypeFrom((m['type'] ?? 'text').toString()),
    required: (m['required'] ?? false) as bool,
    min: (m['min'] is num) ? m['min'] as num : (m['min'] != null ? num.tryParse(m['min'].toString()) : null),
    max: (m['max'] is num) ? m['max'] as num : (m['max'] != null ? num.tryParse(m['max'].toString()) : null),
    maxLength: (m['max'] is int) ? m['max'] as int : (m['max'] != null ? int.tryParse(m['max'].toString()) : null),
    options: (m['options'] is List) ? (m['options'] as List).map((e)=>e.toString()).toList() : null,
  );

  static List<OptionField> parseInitial(dynamic raw) {
    if (raw == null) return [];
    try {
      final data = raw is String ? jsonDecode(raw) : raw;
      if (data is List) {
        return data.map((e)=>OptionField.fromJson(Map<String,dynamic>.from(e as Map))).toList();
      }
    } catch (_) {}
    return [];
  }
}
