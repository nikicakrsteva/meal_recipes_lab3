import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/meal.dart';

// Stores the favorite recipes in the Cloud Firestore collection "favorites".
// Every document id is the id of the meal.
class FavoritesService extends ChangeNotifier {
  FavoritesService._();

  static final FavoritesService instance = FavoritesService._();

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  List<Meal> _favorites = [];
  bool _isLoaded = false;
  String? _error;

  List<Meal> get favorites => _favorites;
  bool get isLoaded => _isLoaded;
  String? get error => _error;

  CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection('favorites');

  void init() {
    _subscription?.cancel();
    _subscription = _collection
        .orderBy('addedAt', descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        _favorites =
            snapshot.docs.map((doc) => Meal.fromMap(doc.data())).toList();
        _isLoaded = true;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _error = 'Could not load favorite recipes.';
        _isLoaded = true;
        notifyListeners();
      },
    );
  }

  bool isFavorite(String mealId) {
    return _favorites.any((meal) => meal.id == mealId);
  }

  Future<void> toggleFavorite(Meal meal) async {
    try {
      final doc = _collection.doc(meal.id);

      if (isFavorite(meal.id)) {
        await doc.delete();
      } else {
        await doc.set({
          ...meal.toMap(),
          'addedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      debugPrint('Could not update favorite: $e');
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
