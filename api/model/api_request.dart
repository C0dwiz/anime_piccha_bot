class ApiRequest {
  final String id;
  final String endpoint;
  final Map<String, dynamic>? parameters;
  final DateTime timestamp;
  final String? userId;
  final int responseTime;
  final bool success;
  final String? error;

  ApiRequest({
    required this.id,
    required this.endpoint,
    this.parameters,
    required this.timestamp,
    this.userId,
    required this.responseTime,
    required this.success,
    this.error,
  });

  factory ApiRequest.fromJson(Map<String, dynamic> json) {
    return ApiRequest(
      id: json['id'],
      endpoint: json['endpoint'],
      parameters: json['parameters'] != null
          ? Map<String, dynamic>.from(json['parameters'])
          : null,
      timestamp: DateTime.parse(json['timestamp']),
      userId: json['user_id'],
      responseTime: json['response_time'],
      success: json['success'],
      error: json['error'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'endpoint': endpoint,
      'parameters': parameters,
      'timestamp': timestamp.toIso8601String(),
      'user_id': userId,
      'response_time': responseTime,
      'success': success,
      'error': error,
    };
  }
}
