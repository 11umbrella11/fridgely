import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../viewmodels/fridge_viewmodel.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/food_model.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override ConsumerState<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    final foods    = ref.watch(foodsProvider);
    final expiring = ref.watch(expiringFoodsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('🧊 나의 냉장고'),
        actions: [
          if (expiring.isNotEmpty)
            Stack(children: [
              IconButton(icon: const Icon(Icons.notifications_outlined),
                onPressed: () => _showExpiryDialog(context, expiring)),
              Positioned(right: 8, top: 8,
                child: Container(padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(color: AppTheme.error, shape: BoxShape.circle),
                  child: Text('${expiring.length}',
                    style: const TextStyle(color: Colors.white, fontSize: 10)))),
            ]),
          IconButton(icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(currentUserIdProvider.notifier).state = null;
              context.go('/login');
            }),
        ],
      ),
      body: foods.isEmpty ? _buildEmpty(context) : _buildFridgeMap(context, foods),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/home/add-food'),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('음식 등록', style: TextStyle(color: Colors.white)),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        selectedItemColor: AppTheme.primary,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.kitchen), label: '냉장고'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book_outlined), label: '레시피'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_outlined), label: '쇼핑'),
        ],
        onTap: (i) {
          setState(() => _tab = i);
          if (i == 1) context.push('/home/recipes');
          if (i == 2) context.push('/home/shopping');
        },
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.kitchen, size: 80, color: AppTheme.secondary),
      const SizedBox(height: 16),
      const Text('냉장고가 비어있어요!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      const Text('음식을 등록해보세요 🥦', style: TextStyle(color: AppTheme.textSecondary)),
      const SizedBox(height: 24),
      ElevatedButton.icon(onPressed: () => context.push('/home/add-food'),
        icon: const Icon(Icons.add), label: const Text('음식 등록')),
    ],
  ));

  Widget _buildFridgeMap(BuildContext context, List<FoodModel> foods) {
    final zoneMap = { for (final z in AppConstants.fridgeZones) z: <FoodModel>[] };
    for (final f in foods) { zoneMap[f.zone]?.add(f); }
    return ListView(padding: const EdgeInsets.all(16),
      children: AppConstants.fridgeZones.map((z) =>
        _ZoneSection(zone: z, foods: zoneMap[z] ?? [])).toList());
  }

  void _showExpiryDialog(BuildContext context, List<FoodModel> foods) => showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('⚠️ 유통기한 임박 식품'),
      content: Column(mainAxisSize: MainAxisSize.min,
        children: foods.map((f) => ListTile(
          leading: const Icon(Icons.warning_amber, color: AppTheme.warning),
          title: Text(f.name),
          subtitle: Text('D-${f.daysLeft} · ${f.expiryDate.toString().substring(0,10)}'),
        )).toList()),
      actions: [
        TextButton(onPressed: () { Navigator.pop(context); context.push('/home/recipes'); },
          child: const Text('레시피 보기')),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('닫기')),
      ],
    ),
  );
}

class _ZoneSection extends ConsumerWidget {
  final String zone; final List<FoodModel> foods;
  const _ZoneSection({required this.zone, required this.foods});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ExpansionTile(
      initiallyExpanded: true,
      leading: const Icon(Icons.inventory_2_outlined, color: AppTheme.primary),
      title: Text(zone, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('${foods.length}개', style: const TextStyle(color: AppTheme.textSecondary)),
      children: foods.isEmpty
        ? [const Padding(padding: EdgeInsets.all(16), child: Text('비어있어요', style: TextStyle(color: AppTheme.textSecondary)))]
        : foods.map((f) => _FoodTile(food: f)).toList(),
    ),
  );
}

class _FoodTile extends ConsumerWidget {
  final FoodModel food; const _FoodTile({required this.food});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Color c = AppTheme.primary;
    String s = 'D-${food.daysLeft}';
    if (food.isExpired) { c = AppTheme.error; s = '만료'; }
    else if (food.isExpiringSoon) { c = AppTheme.warning; }
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: CircleAvatar(backgroundColor: c.withOpacity(0.15),
        child: Icon(Icons.fastfood, color: c)),
      title: Text(food.name, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(food.expiryDate.toString().substring(0,10),
        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
      trailing: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
        child: Text(s, style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: 12))),
      onTap: () => context.push('/home/food/${food.foodId}'),
    );
  }
}
