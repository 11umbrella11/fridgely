import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../viewmodels/recipe_viewmodel.dart';
import '../../viewmodels/fridge_viewmodel.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/recipe_model.dart';

class RecipeListScreen extends ConsumerWidget {
  const RecipeListScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipes = ref.watch(recipesProvider);
    final foods   = ref.watch(foodsProvider);
    final owned   = foods.map((f) => f.name).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('레시피'), actions: [
        IconButton(icon: const Icon(Icons.add),
          onPressed: () => context.push('/home/recipes/new/edit')),
      ]),
      body: recipes.isEmpty
        ? const Center(child: Text('등록된 레시피가 없어요'))
        : ListView.builder(padding: const EdgeInsets.all(16),
            itemCount: recipes.length,
            itemBuilder: (_, i) => _Card(recipe: recipes[i], owned: owned)),
    );
  }
}

class _Card extends StatelessWidget {
  final RecipeModel recipe; final List<String> owned;
  const _Card({required this.recipe, required this.owned});
  @override
  Widget build(BuildContext context) {
    final missing = recipe.getMissingItems(owned);
    final canMake = missing.isEmpty;
    return Card(margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/home/recipes/${recipe.recipeId}'),
        child: Padding(padding: const EdgeInsets.all(16), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(recipe.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: canMake ? AppTheme.primary.withOpacity(0.15) : AppTheme.warning.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20)),
                child: Text(canMake ? '바로 가능! ✅' : '재료 ${missing.length}개 부족',
                  style: TextStyle(color: canMake ? AppTheme.primary : AppTheme.warning,
                    fontSize: 12, fontWeight: FontWeight.w600))),
            ]),
            const SizedBox(height: 8),
            Text('재료: ${recipe.ingredients.join(', ')}',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              maxLines: 2, overflow: TextOverflow.ellipsis),
          ]))));
  }
}
