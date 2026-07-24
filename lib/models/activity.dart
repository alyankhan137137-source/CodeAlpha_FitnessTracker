class Activity {
  final int? id;
  final String type;
  final double value;
  final String unit;
  final DateTime date;
  final int calories;

  Activity({
    this.id,
    required this.type,
    required this.value,
    required this.unit,
    required this.date,
    required this.calories,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'value': value,
      'unit': unit,
      'date': date.toIso8601String(),
      'calories': calories,
    };
  }

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      id: map['id'],
      type: map['type'] ?? 'Unknown',
      value: (map['value'] as num?)?.toDouble() ?? 0.0,
      unit: map['unit'] ?? '',
      date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
      calories: map['calories'] ?? 0,
    );
  }
}
