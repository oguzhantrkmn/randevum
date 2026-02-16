class CityModel {
  final int id;
  final String name;
  final int plateCode;

  CityModel({
    required this.id,
    required this.name,
    required this.plateCode,
  });

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      plateCode: json['plate_code'] is int
          ? json['plate_code']
          : int.parse(json['plate_code'].toString()),
    );
  }
}
