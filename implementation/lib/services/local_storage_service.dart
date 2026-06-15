import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/food_model.dart';
import '../data/models/recipe_model.dart';
import '../data/models/shopping_item_model.dart';
import '../data/models/user_model.dart';

/// SharedPreferences 기반 로컬 저장소 (Firebase 없이 독립 실행)
class LocalStorageService {
  LocalStorageService._();
  static final instance = LocalStorageService._();

  static const _kUser     = 'current_user';
  static const _kFoods    = 'foods';
  static const _kRecipes  = 'recipes';
  static const _kShopping = 'shopping_lists';

  // ── User ──────────────────────────────
  Future<void> saveUser(UserModel u) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kUser, jsonEncode(u.toMap()));
  }

  Future<UserModel?> getUser() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString(_kUser);
    if (s == null) return null;
    return UserModel.fromMap(jsonDecode(s));
  }

  Future<void> deleteUser() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_kUser);
  }

  // ── Foods ─────────────────────────────
  Future<List<FoodModel>> getFoods(String userId) async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString('${_kFoods}_$userId');
    if (s == null) return [];
    final List list = jsonDecode(s);
    return list.map((e) => FoodModel.fromMap(e)).toList();
  }

  Future<void> saveFoods(String userId, List<FoodModel> foods) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('${_kFoods}_$userId', jsonEncode(foods.map((e) => e.toMap()).toList()));
  }

  // ── Recipes ───────────────────────────
  Future<List<RecipeModel>> getRecipes() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString(_kRecipes);
    if (s == null) return _defaultRecipes();
    final List list = jsonDecode(s);
    return list.map((e) => RecipeModel.fromMap(e)).toList();
  }

  Future<void> saveRecipes(List<RecipeModel> recipes) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kRecipes, jsonEncode(recipes.map((e) => e.toMap()).toList()));
  }

  // ── Shopping ──────────────────────────
  Future<List<ShoppingListModel>> getShoppingLists(String userId) async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString('${_kShopping}_$userId');
    if (s == null) return [];
    final List list = jsonDecode(s);
    return list.map((e) => ShoppingListModel.fromMap(e)).toList();
  }

  Future<void> saveShoppingLists(String userId, List<ShoppingListModel> lists) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('${_kShopping}_$userId', jsonEncode(lists.map((e) => e.toMap()).toList()));
  }

  // ── 기본 레시피 데이터 ─────────────────
  List<RecipeModel> _defaultRecipes() => [
    RecipeModel(
      recipeId: 'r1', title: '계란볶음밥',
      ingredients: ['계란', '밥', '간장', '파'], steps: ['계란을 풀어주세요', '밥과 함께 볶아주세요', '간장으로 간하세요'],
      createdBy: 'admin', createdAt: DateTime(2024, 1, 1),
    ),
    RecipeModel(
      recipeId: 'r2', title: '된장찌개',
      ingredients: ['된장', '두부', '감자', '양파', '대파'], steps: ['물을 끓여주세요', '된장을 풀어주세요', '야채를 넣어주세요', '두부를 마지막에 넣어주세요'],
      createdBy: 'admin', createdAt: DateTime(2024, 1, 2),
    ),
    RecipeModel(
      recipeId: 'r3', title: '김치볶음',
      ingredients: ['김치', '돼지고기', '참기름', '설탕'], steps: ['돼지고기를 먼저 볶아주세요', '김치를 넣고 볶아주세요', '참기름으로 마무리해주세요'],
      createdBy: 'admin', createdAt: DateTime(2024, 1, 3),
    ),
    RecipeModel(
      recipeId: 'r4', title: '미역국',
      ingredients: ['미역', '쇠고기', '참기름', '간장'], steps: ['미역을 불려주세요', '참기름에 쇠고기를 볶아주세요', '물을 붓고 끓여주세요', '간장으로 간하세요'],
      createdBy: 'admin', createdAt: DateTime(2024, 1, 4),
    ),
    RecipeModel(
      recipeId: 'r5', title: '순두부찌개',
      ingredients: ['순두부', '김치', '계란', '고춧가루'], steps: ['김치를 볶아주세요', '물을 넣고 끓여주세요', '순두부를 넣어주세요', '계란을 마지막에 넣어주세요'],
      createdBy: 'admin', createdAt: DateTime(2024, 1, 5),
    ),
  ];
}
