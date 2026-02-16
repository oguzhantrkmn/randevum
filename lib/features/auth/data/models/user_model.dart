class UserModel {
  final String id;
  final String? tenantId;
  final String email;
  final String fullName;
  final String role;
  final String? phone;
  final String? avatarUrl;
  final int? cityId;
  final int? districtId;
  final String? cityName;
  final String? districtName;
  final String? businessName;
  final int? categoryId;
  final DateTime createdAt;

  UserModel({
    required this.id,
    this.tenantId,
    required this.email,
    required this.fullName,
    required this.role,
    this.phone,
    this.avatarUrl,
    this.cityId,
    this.districtId,
    this.cityName,
    this.districtName,
    this.businessName,
    this.categoryId,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'].toString(),
      tenantId: json['tenant_id']?.toString(),
      email: json['email'] ?? '',
      fullName: json['full_name'] ?? '',
      role: json['role'] ?? 'customer',
      phone: json['phone'],
      avatarUrl: json['avatar_url'],
      cityId: json['city_id'] != null ? int.tryParse(json['city_id'].toString()) : null,
      districtId: json['district_id'] != null ? int.tryParse(json['district_id'].toString()) : null,
      cityName: json['city_name'],
      districtName: json['district_name'],
      businessName: json['business_name'],
      categoryId: json['category_id'] != null ? int.tryParse(json['category_id'].toString()) : null,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tenant_id': tenantId,
      'email': email,
      'full_name': fullName,
      'role': role,
      'phone': phone,
      'avatar_url': avatarUrl,
      'city_id': cityId,
      'district_id': districtId,
      'business_name': businessName,
    };
  }

  bool get isSuperAdmin => role == 'super_admin';
  bool get isBusinessOwner => role == 'business_owner' || role == 'admin';
  bool get isStaff => role == 'staff';
  bool get isCustomer => role == 'customer';
}
