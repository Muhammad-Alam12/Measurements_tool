class HistoryEntry {
  HistoryEntry({
    required this.id,
    required this.toolId,
    required this.toolName,
    required this.value,
    this.details,
    required this.createdAt,
  });

  final String id;
  final String toolId;
  final String toolName;

  /// Main reading, already formatted with its unit (e.g. "12.4 cm").
  final String value;

  /// Optional extra lines (e.g. "Grade 4.2% · Ratio 1:23.8").
  final String? details;
  final DateTime createdAt;

  String toShareText() {
    final b = StringBuffer('$toolName: $value');
    if (details != null && details!.isNotEmpty) b.write('\n$details');
    b.write('\nMeasured with MeasureKit');
    return b.toString();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'toolId': toolId,
    'toolName': toolName,
    'value': value,
    'details': details,
    'createdAt': createdAt.toIso8601String(),
  };

  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
    id: j['id'] as String,
    toolId: j['toolId'] as String,
    toolName: j['toolName'] as String,
    value: j['value'] as String,
    details: j['details'] as String?,
    createdAt:
        DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
  );
}
