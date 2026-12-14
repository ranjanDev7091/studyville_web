class CategoryModel {
  final int id;
  final String name;
  final String icon;

  CategoryModel({required this.id, required this.name, required this.icon});

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['PR_CATEGORY_ID'] ?? 0,
      name: json['PR_NAME'] ?? '',
      icon: json['PR_ICON'] ?? '',
    );
  }
}