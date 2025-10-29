class CalculationHistory {
  final String expression;
  final String result;
  final DateTime timestamp;
  final String calculatorType; // 'basic' or 'scientific'

  CalculationHistory({
    required this.expression,
    required this.result,
    required this.timestamp,
    required this.calculatorType,
  });

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'expression': expression,
      'result': result,
      'timestamp': timestamp.toIso8601String(),
      'calculatorType': calculatorType,
    };
  }

  // Create from JSON
  factory CalculationHistory.fromJson(Map<String, dynamic> json) {
    return CalculationHistory(
      expression: json['expression'] as String,
      result: json['result'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      calculatorType: json['calculatorType'] as String,
    );
  }

  // Format timestamp for display
  String getFormattedTime() {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}일 전';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}시간 전';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}분 전';
    } else {
      return '방금 전';
    }
  }
}
