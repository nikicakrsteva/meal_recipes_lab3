import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/favorites_service.dart';

// Heart button that adds / removes a recipe from the favorites.
class FavoriteButton extends StatelessWidget {
  final Meal meal;

  const FavoriteButton({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FavoritesService.instance,
      builder: (context, _) {
        final isFavorite = FavoritesService.instance.isFavorite(meal.id);

        return Material(
          color: Colors.white70,
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
            onPressed: () => FavoritesService.instance.toggleFavorite(meal),
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
            ),
          ),
        );
      },
    );
  }
}
