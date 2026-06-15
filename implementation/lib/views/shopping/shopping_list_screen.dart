import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../viewmodels/recipe_viewmodel.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/shopping_item_model.dart';

class ShoppingListScreen extends ConsumerWidget {
  const ShoppingListScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(shoppingListsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('쇼핑리스트')),
      body: lists.isEmpty
        ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.shopping_cart_outlined, size: 64, color: AppTheme.secondary),
            SizedBox(height: 16),
            Text('쇼핑리스트가 없어요', style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            Text('레시피에서 쇼핑리스트를 만들어보세요!', style: TextStyle(color: AppTheme.textSecondary)),
          ]))
        : ListView.builder(padding: const EdgeInsets.all(16),
            itemCount: lists.length,
            itemBuilder: (_, i) => _Card(list: lists[i], index: i)),
    );
  }
}

class _Card extends ConsumerStatefulWidget {
  final ShoppingListModel list; final int index;
  const _Card({required this.list, required this.index});
  @override ConsumerState<_Card> createState() => _CardState();
}
class _CardState extends ConsumerState<_Card> {
  late ShoppingListModel _list;
  @override void initState() { super.initState(); _list = widget.list; }

  @override
  Widget build(BuildContext context) {
    final checked = _list.items.where((i) => i.isChecked).length;
    final total   = _list.items.length;
    return Card(margin: const EdgeInsets.only(bottom: 14),
      child: Padding(padding: const EdgeInsets.all(16), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.shopping_basket_outlined, color: AppTheme.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(_list.recipeTitle ?? '쇼핑리스트',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15))),
            Text('$checked / $total', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          ]),
          const SizedBox(height: 6),
          LinearProgressIndicator(value: total == 0 ? 0 : checked / total,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation(AppTheme.primary)),
          const SizedBox(height: 12),
          ..._list.items.asMap().entries.map((e) => CheckboxListTile(dense: true,
            value: e.value.isChecked, activeColor: AppTheme.primary,
            title: Text(e.value.name, style: TextStyle(
              decoration: e.value.isChecked ? TextDecoration.lineThrough : null,
              color: e.value.isChecked ? AppTheme.textSecondary : AppTheme.textPrimary)),
            onChanged: (v) {
              setState(() {
                _list.items[e.key] = e.value.copyWith(isChecked: v ?? false);
              });
              ref.read(shoppingListsProvider.notifier).updateList(_list);
            })),
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => ref.read(shoppingListsProvider.notifier).deleteList(_list.listId),
              icon: const Icon(Icons.delete_outline, color: AppTheme.error, size: 18),
              label: const Text('삭제', style: TextStyle(color: AppTheme.error)))),
        ])));
  }
}
