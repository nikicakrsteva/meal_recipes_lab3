class Ingredient {
  final String name;
  final String measure;

  Ingredient({required this.name, required this.measure});
}

class Meal {
  final String id;
  final String name;
  final String image;
  final String category;
  final String instructions;
  final String youtube;
  final List<Ingredient> ingredients;

  Meal({
    required this.id,
    required this.name,
    required this.image,
    this.category = '',
    this.instructions = '',
    this.youtube = '',
    this.ingredients = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'category': category,
    };
  }

  factory Meal.fromMap(Map<String, dynamic> map) {
    return Meal(
      id: (map['id'] ?? '').toString(),
      name: map['name'] ?? 'Unknown meal',
      image: map['image'] ?? '',
      category: map['category'] ?? '',
    );
  }

  factory Meal.fromJson(Map<String, dynamic> json) {
    final List<Ingredient> ingredientList = [];

    for (int i = 1; i <= 20; i++) {
      final ingredient = (json['strIngredient$i'] ?? '').toString().trim();
      final measure = (json['strMeasure$i'] ?? '').toString().trim();

      if (ingredient.isNotEmpty) {
        ingredientList.add(
          Ingredient(name: ingredient, measure: measure),
        );
      }
    }

    return Meal(
      id: (json['idMeal'] ?? '').toString(),
      name: json['strMeal'] ?? 'Unknown meal',
      image: json['strMealThumb'] ?? '',
      category: json['strCategory'] ?? '',
      instructions: json['strInstructions'] ?? '',
      youtube: json['strYoutube'] ?? '',
      ingredients: ingredientList,
    );
  }
}
