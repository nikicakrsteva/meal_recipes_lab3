import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/favorite_button.dart';

class RecipeDetailsScreen extends StatefulWidget {
  final Meal meal;

  const RecipeDetailsScreen({super.key, required this.meal});

  @override
  State<RecipeDetailsScreen> createState() => _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState extends State<RecipeDetailsScreen> {
  final ApiService api = ApiService();
  late Future<Meal> recipeFuture;

  @override
  void initState() {
    super.initState();
    recipeFuture = api.getMealDetails(widget.meal.id);
  }

  Future<void> openYoutube(String link) async {
    final uri = Uri.tryParse(link);
    if (uri == null) return;

    final opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the YouTube link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe details'),
      ),
      body: FutureBuilder<Meal>(
        future: recipeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load recipe details.'),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        recipeFuture = api.getMealDetails(widget.meal.id);
                      });
                    },
                    child: const Text('Try again'),
                  ),
                ],
              ),
            );
          }

          final meal = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Stack(
                children: [
                  Image.network(
                    meal.image,
                    height: 240,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 240,
                        color: Colors.orange.shade50,
                        child: const Icon(Icons.restaurant, size: 60),
                      );
                    },
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: FavoriteButton(meal: meal),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.name,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (meal.category.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        'Category: ${meal.category}',
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ],
                    const SizedBox(height: 22),
                    const Text(
                      'Ingredients',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (meal.ingredients.isEmpty)
                      const Text('No ingredients available.')
                    else
                      ...meal.ingredients.map(
                        (ingredient) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('•  '),
                              Expanded(
                                child: Text(
                                  ingredient.measure.isEmpty
                                      ? ingredient.name
                                      : '${ingredient.measure} ${ingredient.name}',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 22),
                    const Text(
                      'Instructions',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      meal.instructions.isEmpty
                          ? 'No instructions available.'
                          : meal.instructions,
                      style: const TextStyle(height: 1.5, fontSize: 15),
                    ),
                    if (meal.youtube.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      OutlinedButton.icon(
                        onPressed: () => openYoutube(meal.youtube),
                        icon: const Icon(Icons.play_circle_outline),
                        label: const Text('Watch on YouTube'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
