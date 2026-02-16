class DistrictModel {
  final int id;
  final int cityId;
  final String name;

  DistrictModel({
    required this.id,
    required this.cityId,
    required this.name,
  });

  factory DistrictModel.fromJson(Map<String, dynamic> json) {
    return DistrictModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      cityId: json['city_id'] is int ? json['city_id'] : int.parse(json['city_id'].toString()),
      name: json['name'] ?? '',
    );
  }
}
