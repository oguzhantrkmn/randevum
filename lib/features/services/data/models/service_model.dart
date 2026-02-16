class ServiceModel {
  final String id;
  final String tenantId;
  final String name;
  final int duration; // minutes
  final double price;
  final String? description;
  final bool isActive;
  final DateTime createdAt;

  ServiceModel({
    required this.id,
    required this.tenantId,
    required this.name,
    required this.duration,
    required this.price,
    this.description,
    this.isActive = true,
    required this.createdAt,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'].toString(),
      tenantId: json['tenant_id'].toString(),
      name: json['name'] ?? '',
      duration: _toInt(json['duration'], fallback: 30),
      price: _toDouble(json['price']),
      description: json['description'],
      isActive: json['is_active'] == true || json['is_active'] == 1,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _toInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'duration': duration,
      'price': price,
      'description': description,
      'is_active': isActive,
    };
  }
}
