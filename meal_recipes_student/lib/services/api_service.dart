import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';

class ApiService {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  Future<List<FoodCategory>> getCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories.php'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List categories = data['categories'] ?? [];
      return categories
          .map((item) => FoodCategory.fromJson(item))
          .toList();
    }

    throw Exception('Could not load categories.');
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final uri = Uri.parse('$baseUrl/filter.php').replace(
      queryParameters: {'c': category},
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];
      return meals.map((item) => Meal.fromJson(item)).toList();
    }

    throw Exception('Could not load meals.');
  }

  Future<List<Meal>> searchMeals(String query) async {
    final uri = Uri.parse('$baseUrl/search.php').replace(
      queryParameters: {'s': query},
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];
      return meals.map((item) => Meal.fromJson(item)).toList();
    }

    throw Exception('Search failed.');
  }

  Future<Meal> getMealDetails(String id) async {
    final uri = Uri.parse('$baseUrl/lookup.php').replace(
      queryParameters: {'i': id},
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];

      if (meals.isNotEmpty) {
        return Meal.fromJson(meals.first);
      }
    }

    throw Exception('Could not load recipe details.');
  }

  Future<Meal> getRandomMeal() async {
    final response = await http.get(
      Uri.parse('$baseUrl/random.php'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];

      if (meals.isNotEmpty) {
        return Meal.fromJson(meals.first);
      }
    }

    throw Exception('Could not load a random recipe.');
  }
}
