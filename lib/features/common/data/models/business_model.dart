class BusinessModel {
  final String id;
  final String businessName;
  final String? email;
  final String? phone;
  final String? logoUrl;
  final int? categoryId;
  final String? categoryName;
  final String? categoryIcon;
  final int? cityId;
  final String? cityName;
  final int? districtId;
  final String? districtName;
  final int serviceCount;

  BusinessModel({
    required this.id,
    required this.businessName,
    this.email,
    this.phone,
    this.logoUrl,
    this.categoryId,
    this.categoryName,
    this.categoryIcon,
    this.cityId,
    this.cityName,
    this.districtId,
    this.districtName,
    this.serviceCount = 0,
  });

  factory BusinessModel.fromJson(Map<String, dynamic> json) {
    return BusinessModel(
      id: json['id'].toString(),
      businessName: json['business_name'] ?? '',
      email: json['email'],
      phone: json['phone'],
      logoUrl: json['logo_url'],
      categoryId: json['category_id'] != null ? int.tryParse(json['category_id'].toString()) : null,
      categoryName: json['category_name'],
      categoryIcon: json['category_icon'],
      cityId: json['city_id'] != null ? int.tryParse(json['city_id'].toString()) : null,
      cityName: json['city_name'],
      districtId: json['district_id'] != null ? int.tryParse(json['district_id'].toString()) : null,
      districtName: json['district_name'],
      serviceCount: json['service_count'] is int
          ? json['service_count']
          : int.tryParse(json['service_count']?.toString() ?? '0') ?? 0,
    );
  }
}

class BusinessDetailModel extends BusinessModel {
  final List<BusinessServiceModel> services;
  final List<BusinessWorkingHour> workingHours;
  final List<BusinessStaffModel> staff;
  final List<BusinessPhotoModel> photos;
  final double? latitude;
  final double? longitude;
  final String? address;
  final String? description;

  BusinessDetailModel({
    required super.id,
    required super.businessName,
    super.email,
    super.phone,
    super.logoUrl,
    super.categoryId,
    super.categoryName,
    super.categoryIcon,
    super.cityId,
    super.cityName,
    super.districtId,
    super.districtName,
    super.serviceCount,
    this.services = const [],
    this.workingHours = const [],
    this.staff = const [],
    this.photos = const [],
    this.latitude,
    this.longitude,
    this.address,
    this.description,
  });

  bool get hasLocation => latitude != null && longitude != null;

  factory BusinessDetailModel.fromJson(Map<String, dynamic> json) {
    return BusinessDetailModel(
      id: json['id'].toString(),
      businessName: json['business_name'] ?? '',
      email: json['email'],
      phone: json['phone'],
      logoUrl: json['logo_url'],
      categoryId: json['category_id'] != null ? int.tryParse(json['category_id'].toString()) : null,
      categoryName: json['category_name'],
      categoryIcon: json['category_icon'],
      cityId: json['city_id'] != null ? int.tryParse(json['city_id'].toString()) : null,
      cityName: json['city_name'],
      districtId: json['district_id'] != null ? int.tryParse(json['district_id'].toString()) : null,
      districtName: json['district_name'],
      address: json['address'],
      description: json['description'],
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      services: (json['services'] as List<dynamic>?)
              ?.map((s) => BusinessServiceModel.fromJson(s))
              .toList() ??
          [],
      workingHours: (json['working_hours'] as List<dynamic>?)
              ?.map((w) => BusinessWorkingHour.fromJson(w))
              .toList() ??
          [],
      staff: (json['staff'] as List<dynamic>?)
              ?.map((s) => BusinessStaffModel.fromJson(s))
              .toList() ??
          [],
      photos: (json['photos'] as List<dynamic>?)
              ?.map((p) => BusinessPhotoModel.fromJson(p))
              .toList() ??
          [],
    );
  }
}

class BusinessPhotoModel {
  final String id;
  final String photoUrl;
  final int sortOrder;

  BusinessPhotoModel({
    required this.id,
    required this.photoUrl,
    this.sortOrder = 0,
  });

  factory BusinessPhotoModel.fromJson(Map<String, dynamic> json) {
    return BusinessPhotoModel(
      id: json['id'].toString(),
      photoUrl: json['photo_url'] ?? '',
      sortOrder: json['sort_order'] is int ? json['sort_order'] : int.tryParse(json['sort_order']?.toString() ?? '0') ?? 0,
    );
  }
}

class BusinessServiceModel {
  final String id;
  final String name;
  final int duration;
  final double price;
  final String? description;

  BusinessServiceModel({
    required this.id,
    required this.name,
    required this.duration,
    required this.price,
    this.description,
  });

  factory BusinessServiceModel.fromJson(Map<String, dynamic> json) {
    return BusinessServiceModel(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      duration: json['duration'] is int ? json['duration'] : int.tryParse(json['duration'].toString()) ?? 0,
      price: (json['price'] is num ? json['price'] : double.tryParse(json['price']?.toString() ?? '0') ?? 0).toDouble(),
      description: json['description'],
    );
  }
}

class BusinessWorkingHour {
  final int dayOfWeek;
  final bool isOpen;
  final String openTime;
  final String closeTime;

  BusinessWorkingHour({
    required this.dayOfWeek,
    required this.isOpen,
    required this.openTime,
    required this.closeTime,
  });

  factory BusinessWorkingHour.fromJson(Map<String, dynamic> json) {
    return BusinessWorkingHour(
      dayOfWeek: json['day_of_week'] is int ? json['day_of_week'] : int.parse(json['day_of_week'].toString()),
      isOpen: json['is_open'] == 1 || json['is_open'] == true,
      openTime: json['open_time'] ?? '09:00',
      closeTime: json['close_time'] ?? '18:00',
    );
  }
}

class BusinessStaffModel {
  final String id;
  final String fullName;
  final String? avatarUrl;

  BusinessStaffModel({
    required this.id,
    required this.fullName,
    this.avatarUrl,
  });

  factory BusinessStaffModel.fromJson(Map<String, dynamic> json) {
    return BusinessStaffModel(
      id: json['id'].toString(),
      fullName: json['full_name'] ?? '',
      avatarUrl: json['avatar_url'],
    );
  }
}
