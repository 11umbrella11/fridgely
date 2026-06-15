import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/recipe_model.dart';
import '../data/models/shopping_item_model.dart';
import '../services/local_storage_service.dart';
import 'fridge_viewmodel.dart';

final recipesProvider = StateNotifierProvider<RecipesNotifier, List<RecipeModel>>((ref) {
  return RecipesNotifier();
});

final shoppingListsProvider = StateNotifierProvider<ShoppingNotifier, List<ShoppingListModel>>((ref) {
  return ShoppingNotifier(ref);
});

class RecipesNotifier extends StateNotifier<List<RecipeModel>> {
  final _storage = LocalStorageService.instance;
  final _uuid = const Uuid();

  RecipesNotifier() : super([]) { _load(); }

  Future<void> _load() async {
    state = await _storage.getRecipes();
  }

  Future<void> addRecipe({required String title, required List<String> ingredients, required List<String> steps}) async {
    final recipe = RecipeModel(
      recipeId: _uuid.v4(), title: title, ingredients: ingredients,
      steps: steps, createdBy: 'user', createdAt: DateTime.now(),
    );
    state = [...state, recipe];
    await _storage.saveRecipes(state);
  }

  Future<void> editRecipe(RecipeModel updated) async {
    state = state.map((r) => r.recipeId == updated.recipeId ? updated : r).toList();
    await _storage.saveRecipes(state);
  }

  Future<void> deleteRecipe(String recipeId) async {
    state = state.where((r) => r.recipeId != recipeId).toList();
    await _storage.saveRecipes(state);
  }
}

class ShoppingNotifier extends StateNotifier<List<ShoppingListModel>> {
  final Ref _ref;
  final _storage = LocalStorageService.instance;
  final _uuid = const Uuid();

  ShoppingNotifier(this._ref) : super([]) { _load(); }

  String get _uid => _ref.read(currentUserIdProvider) ?? 'guest';

  Future<void> _load() async {
    state = await _storage.getShoppingLists(_uid);
  }

  Future<ShoppingListModel> generateFromRecipe({
    required RecipeModel recipe, required List<String> ownedFoodNames,
  }) async {
    final missing = recipe.getMissingItems(ownedFoodNames);
    final list = ShoppingListModel(
      listId: _uuid.v4(), userId: _uid, recipeTitle: recipe.title,
      items: missing.map((n) => ShoppingItemModel(itemId: _uuid.v4(), name: n)).toList(),
      createdAt: DateTime.now(),
    );
    state = [list, ...state];
    await _storage.saveShoppingLists(_uid, state);
    return list;
  }

  Future<void> updateList(ShoppingListModel updated) async {
    state = state.map((l) => l.listId == updated.listId ? updated : l).toList();
    await _storage.saveShoppingLists(_uid, state);
  }

  Future<void> deleteList(String listId) async {
    state = state.where((l) => l.listId != listId).toList();
    await _storage.saveShoppingLists(_uid, state);
  }
}
