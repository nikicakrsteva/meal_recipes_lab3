class FoodCategory {
  final String name;
  final String image;
  final String description;

  FoodCategory({
    required this.name,
    required this.image,
    required this.description,
  });

  factory FoodCategory.fromJson(Map<String, dynamic> json) {
    return FoodCategory(
      name: json['strCategory'] ?? '',
      image: json['strCategoryThumb'] ?? '',
      description: json['strCategoryDescription'] ?? '',
    );
  }
}
