import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/meal_card.dart';
import 'favorites_screen.dart';
import 'recipe_details_screen.dart';

class MealsScreen extends StatefulWidget {
  final String category;

  const MealsScreen({super.key, required this.category});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final ApiService api = ApiService();
  final TextEditingController searchController = TextEditingController();

  List<Meal> meals = [];
  bool isLoading = true;
  bool isSearching = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadMeals();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadMeals() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
      isSearching = false;
    });

    try {
      final result = await api.getMealsByCategory(widget.category);
      if (!mounted) return;
      setState(() {
        meals = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = 'There was a problem loading the meals.';
        isLoading = false;
      });
    }
  }

  Future<void> searchMeals(String query) async {
    if (query.trim().isEmpty) {
      loadMeals();
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      isSearching = true;
    });

    try {
      // The search endpoint searches all meals, so keep only results
      // that belong to the currently selected category.
      final results = await api.searchMeals(query.trim());
      final categoryResults = results.where((meal) {
        return meal.category.toLowerCase() == widget.category.toLowerCase();
      }).toList();

      if (!mounted) return;
      setState(() {
        meals = categoryResults;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = 'Search could not be completed.';
        isLoading = false;
      });
    }
  }

  Future<void> openRandomRecipe() async {
    try {
      final meal = await api.getRandomMeal();
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RecipeDetailsScreen(meal: meal),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load a random recipe.')),
      );
    }
  }

  void openMeal(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeDetailsScreen(meal: meal),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        actions: [
          IconButton(
            tooltip: 'Favorite recipes',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FavoritesScreen(),
                ),
              );
            },
            icon: const Icon(Icons.favorite),
          ),
          IconButton(
            tooltip: 'Random recipe',
            onPressed: openRandomRecipe,
            icon: const Icon(Icons.shuffle),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: TextField(
              controller: searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: searchMeals,
              decoration: InputDecoration(
                hintText: 'Search meals...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Search',
                  onPressed: () => searchMeals(searchController.text),
                  icon: const Icon(Icons.arrow_forward),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          if (isSearching && !isLoading)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                'Search results in ${widget.category}',
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(errorMessage!),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: loadMeals,
                              child: const Text('Try again'),
                            ),
                          ],
                        ),
                      )
                    : meals.isEmpty
                        ? const Center(child: Text('No meals found.'))
                        : GridView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: meals.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.88,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                            itemBuilder: (context, index) {
                              final meal = meals[index];
                              return MealCard(
                                meal: meal,
                                onTap: () => openMeal(meal),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
