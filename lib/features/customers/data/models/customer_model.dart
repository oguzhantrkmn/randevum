class CustomerModel {
  final String id;
  final String tenantId;
  final String firstName;
  final String lastName;
  final String? phone;
  final String? email;
  final String? notes;
  final DateTime createdAt;

  CustomerModel({
    required this.id,
    required this.tenantId,
    required this.firstName,
    required this.lastName,
    this.phone,
    this.email,
    this.notes,
    required this.createdAt,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'].toString(),
      tenantId: json['tenant_id']?.toString() ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      phone: json['phone'],
      email: json['email'],
      notes: json['notes'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }
}
