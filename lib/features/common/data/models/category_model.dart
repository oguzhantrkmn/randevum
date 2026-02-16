class CategoryModel {
  final int id;
  final String name;
  final String icon;
  final bool isActive;

  CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    this.isActive = true,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      icon: json['icon'] ?? 'category',
      isActive: json['is_active'] == 1 || json['is_active'] == true,
    );
  }
}
