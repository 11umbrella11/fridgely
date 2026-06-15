import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/fridge_viewmodel.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';

class FoodDetailScreen extends ConsumerWidget {
  final String foodId;
  const FoodDetailScreen({super.key, required this.foodId});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foods = ref.watch(foodsProvider);
    final food  = foods.where((f) => f.foodId == foodId).firstOrNull;
    if (food == null) return Scaffold(appBar: AppBar(), body: const Center(child: Text('식품을 찾을 수 없어요')));

    Color sc = AppTheme.primary; String sm = '신선해요 ✅';
    if (food.isExpired)        { sc = AppTheme.error;   sm = '소비기한 지남 ❌'; }
    else if (food.isExpiringSoon) { sc = AppTheme.warning; sm = 'D-${food.daysLeft} 임박 ⚠️'; }

    return Scaffold(
      appBar: AppBar(title: Text(food.name), actions: [
        IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async {
          final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
            title: const Text('삭제'), content: Text('${food.name}을(를) 삭제할까요?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('취소')),
              TextButton(onPressed: () => Navigator.pop(context, true),
                child: const Text('삭제', style: TextStyle(color: AppTheme.error))),
            ]));
          if (ok == true) {
            await ref.read(foodsProvider.notifier).deleteFood(food.foodId);
            if (context.mounted) context.pop();
          }
        }),
      ]),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: sc.withOpacity(0.12), borderRadius: BorderRadius.circular(12),
            border: Border.all(color: sc.withOpacity(0.4))),
          child: Row(children: [
            Icon(Icons.info_outline, color: sc),
            const SizedBox(width: 10),
            Text(sm, style: TextStyle(color: sc, fontWeight: FontWeight.w600, fontSize: 16)),
          ])),
        const SizedBox(height: 24),
        _row(Icons.label_outline, '음식 이름', food.name),
        _row(Icons.calendar_today, '소비기한', DateFormat('yyyy년 MM월 dd일').format(food.expiryDate)),
        _row(Icons.place_outlined, '보관 위치', '${food.zone} · ${food.slot}번'),
        _row(Icons.access_time, '등록일', DateFormat('yyyy.MM.dd').format(food.createdAt)),
        const SizedBox(height: 28),
        const Text('보관 위치 변경', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: AppConstants.fridgeZones.map((z) =>
          ChoiceChip(label: Text(z), selected: food.zone == z,
            selectedColor: AppTheme.primary.withOpacity(0.2),
            onSelected: (_) => ref.read(foodsProvider.notifier).updatePosition(food.foodId, z, food.slot),
          )).toList()),
        const SizedBox(height: 28),
        ElevatedButton.icon(
          onPressed: () => context.push('/home/recipes'),
          icon: const Icon(Icons.menu_book_outlined),
          label: const Text('이 식품으로 만들 수 있는 레시피 보기')),
      ]),
    );
  }

  Widget _row(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(children: [
      Icon(icon, color: AppTheme.textSecondary, size: 20),
      const SizedBox(width: 12),
      Text('$label  ', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
      const Spacer(),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
    ]));
}
