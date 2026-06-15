import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../viewmodels/recipe_viewmodel.dart';
import '../../viewmodels/fridge_viewmodel.dart';
import '../../core/theme/app_theme.dart';

class RecipeDetailScreen extends ConsumerWidget {
  final String recipeId;
  const RecipeDetailScreen({super.key, required this.recipeId});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipes = ref.watch(recipesProvider);
    final recipe  = recipes.where((r) => r.recipeId == recipeId).firstOrNull;
    if (recipe == null) return Scaffold(appBar: AppBar(), body: const Center(child: Text('레시피를 찾을 수 없어요')));
    final foods   = ref.watch(foodsProvider);
    final owned   = foods.map((f) => f.name).toList();
    final missing = recipe.getMissingItems(owned);

    return Scaffold(
      appBar: AppBar(title: Text(recipe.title), actions: [
        IconButton(icon: const Icon(Icons.edit_outlined),
          onPressed: () => context.push('/home/recipes/${recipe.recipeId}/edit')),
      ]),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        _sec(Icons.shopping_basket_outlined, '재료'),
        const SizedBox(height: 10),
        ...recipe.ingredients.map((ing) {
          final owned2 = !missing.contains(ing);
          return ListTile(dense: true,
            leading: Icon(owned2 ? Icons.check_circle : Icons.radio_button_unchecked,
              color: owned2 ? AppTheme.primary : AppTheme.textSecondary, size: 20),
            title: Text(ing, style: TextStyle(color: owned2 ? AppTheme.textPrimary : AppTheme.textSecondary)),
            trailing: owned2 ? null : const Text('구매 필요', style: TextStyle(color: AppTheme.warning, fontSize: 12)));
        }),
        const SizedBox(height: 20),
        _sec(Icons.format_list_numbered, '조리법'),
        const SizedBox(height: 10),
        ...recipe.steps.asMap().entries.map((e) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(radius: 14, backgroundColor: AppTheme.primary,
              child: Text('${e.key+1}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
            const SizedBox(width: 12),
            Expanded(child: Text(e.value, style: const TextStyle(fontSize: 15, height: 1.5))),
          ]))),
        if (missing.isNotEmpty) ...[
          const SizedBox(height: 24),
          Container(padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppTheme.warning.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.warning.withOpacity(0.3))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('부족한 재료', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.warning)),
              const SizedBox(height: 6),
              Text(missing.join(', '), style: const TextStyle(color: AppTheme.textSecondary)),
            ])),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () async {
              await ref.read(shoppingListsProvider.notifier).generateFromRecipe(
                recipe: recipe, ownedFoodNames: owned);
              if (context.mounted) context.push('/home/shopping');
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.warning),
            icon: const Icon(Icons.shopping_cart_outlined),
            label: const Text('쇼핑리스트 만들기')),
        ],
        const SizedBox(height: 30),
      ]),
    );
  }

  Widget _sec(IconData icon, String title) => Row(children: [
    Icon(icon, color: AppTheme.primary, size: 22),
    const SizedBox(width: 8),
    Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
  ]);
}
