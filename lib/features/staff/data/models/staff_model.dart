class StaffModel {
  final String id;
  final String tenantId;
  final String name;
  final String? email;
  final String? phone;

  StaffModel({
    required this.id,
    required this.tenantId,
    required this.name,
    this.email,
    this.phone,
  });

  factory StaffModel.fromJson(Map<String, dynamic> json) {
    return StaffModel(
      id: json['id'].toString(),
      tenantId: json['tenant_id']?.toString() ?? '',
      name: json['name'] ?? json['full_name'] ?? '',
      email: json['email'],
      phone: json['phone'],
    );
  }
}
