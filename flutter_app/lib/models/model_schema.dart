class FieldChoice {
  final dynamic value;
  final String label;

  FieldChoice({required this.value, required this.label});

  factory FieldChoice.fromJson(Map<String, dynamic> json) {
    return FieldChoice(
      value: json['value'],
      label: json['label']?.toString() ?? '',
    );
  }
}

class SchemaField {
  final String name;
  final String label;
  final String type; // 'int', 'float', 'choice'
  final double? min;
  final double? max;
  final dynamic defaultValue;
  final double? step;
  final String? unit;
  final String? description;
  final List<FieldChoice>? choices;

  SchemaField({
    required this.name,
    required this.label,
    required this.type,
    this.min,
    this.max,
    this.defaultValue,
    this.step,
    this.unit,
    this.description,
    this.choices,
  });

  factory SchemaField.fromJson(Map<String, dynamic> json) {
    List<FieldChoice>? parsedChoices;
    if (json['choices'] != null) {
      parsedChoices = (json['choices'] as List)
          .map((c) => FieldChoice.fromJson(c as Map<String, dynamic>))
          .toList();
    }

    return SchemaField(
      name: json['name']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      type: json['type']?.toString() ?? 'float',
      min: (json['min'] as num?)?.toDouble(),
      max: (json['max'] as num?)?.toDouble(),
      defaultValue: json['default'],
      step: (json['step'] as num?)?.toDouble(),
      unit: json['unit']?.toString(),
      description: json['description']?.toString(),
      choices: parsedChoices,
    );
  }
}

class ModelSchema {
  final String modelId;
  final String title;
  final String description;
  final List<SchemaField> fields;

  ModelSchema({
    required this.modelId,
    required this.title,
    required this.description,
    required this.fields,
  });

  factory ModelSchema.fromJson(Map<String, dynamic> json) {
    var rawFields = json['fields'] as List? ?? [];
    return ModelSchema(
      modelId: json['model_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      fields: rawFields.map((f) => SchemaField.fromJson(f as Map<String, dynamic>)).toList(),
    );
  }
}
