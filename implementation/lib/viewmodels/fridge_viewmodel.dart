import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/food_model.dart';
import '../services/local_storage_service.dart';
import '../services/auth_service.dart';

final currentUserIdProvider = StateProvider<String?>((ref) => null);

final foodsProvider = StateNotifierProvider<FoodsNotifier, List<FoodModel>>((ref) {
  return FoodsNotifier(ref);
});

final expiringFoodsProvider = Provider<List<FoodModel>>((ref) {
  final foods = ref.watch(foodsProvider);
  return foods.where((f) => f.isExpiringSoon && !f.isExpired).toList();
});

class FoodsNotifier extends StateNotifier<List<FoodModel>> {
  final Ref _ref;
  final _storage = LocalStorageService.instance;
  final _uuid = const Uuid();

  FoodsNotifier(this._ref) : super([]) {
    _loadFoods();
  }

  String get _uid => _ref.read(currentUserIdProvider) ?? 'guest';

  Future<void> _loadFoods() async {
    final foods = await _storage.getFoods(_uid);
    state = foods;
  }

  Future<void> addFood({
    required String name, required DateTime expiryDate,
    String? barcode, String zone = '냉장실 중단', String slot = '1',
  }) async {
    final food = FoodModel(
      foodId: _uuid.v4(), userId: _uid, name: name,
      expiryDate: expiryDate, barcode: barcode,
      zone: zone, slot: slot, createdAt: DateTime.now(),
    );
    state = [...state, food];
    await _storage.saveFoods(_uid, state);
  }

  Future<void> updatePosition(String foodId, String zone, String slot) async {
    state = state.map((f) => f.foodId == foodId ? f.copyWith(zone: zone, slot: slot) : f).toList();
    await _storage.saveFoods(_uid, state);
  }

  Future<void> deleteFood(String foodId) async {
    state = state.where((f) => f.foodId != foodId).toList();
    await _storage.saveFoods(_uid, state);
  }

  Future<void> reload() => _loadFoods();
}
