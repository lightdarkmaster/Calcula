class CalculationEntry {
  final int? id;
  final String expression;
  final String result;
  final String calculationMode; // standard | scientific
  final String angleMode; // deg | rad
  final DateTime createdAt;

  const CalculationEntry({
    this.id,
    required this.expression,
    required this.result,
    required this.calculationMode,
    required this.angleMode,
    required this.createdAt,
  });

  CalculationEntry copyWith({
    int? id,
    String? expression,
    String? result,
    String? calculationMode,
    String? angleMode,
    DateTime? createdAt,
  }) {
    return CalculationEntry(
      id: id ?? this.id,
      expression: expression ?? this.expression,
      result: result ?? this.result,
      calculationMode: calculationMode ?? this.calculationMode,
      angleMode: angleMode ?? this.angleMode,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'expression': expression,
      'result': result,
      'calculation_mode': calculationMode,
      'angle_mode': angleMode,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory CalculationEntry.fromMap(Map<String, dynamic> map) {
    return CalculationEntry(
      id: map['id'] as int?,
      expression: map['expression'] as String? ?? '',
      result: map['result'] as String? ?? '',
      calculationMode: map['calculation_mode'] as String? ?? 'standard',
      angleMode: map['angle_mode'] as String? ?? 'deg',
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
