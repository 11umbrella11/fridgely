import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/fridge_viewmodel.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';

class AddFoodScreen extends ConsumerStatefulWidget {
  const AddFoodScreen({super.key});
  @override ConsumerState<AddFoodScreen> createState() => _State();
}
class _State extends ConsumerState<AddFoodScreen> {
  final _fk = GlobalKey<FormState>();
  final _nc = TextEditingController();
  DateTime? _expiry;
  String _zone = AppConstants.fridgeZones[1];
  bool _loading = false;

  @override void dispose() { _nc.dispose(); super.dispose(); }

  Future<void> _pickDate() async {
    final p = await showDatePicker(context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365*3)));
    if (p != null) setState(() => _expiry = p);
  }

  Future<void> _save() async {
    if (!_fk.currentState!.validate()) return;
    if (_expiry == null) { ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('소비기한을 선택해주세요'))); return; }
    setState(() => _loading = true);
    await ref.read(foodsProvider.notifier).addFood(
      name: _nc.text.trim(), expiryDate: _expiry!, zone: _zone);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('음식이 등록되었어요! 🎉'), backgroundColor: AppTheme.primary));
      context.pop();
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('음식 등록')),
    body: Form(key: _fk, child: ListView(padding: const EdgeInsets.all(20), children: [
      // 아이콘 영역
      Container(height: 120, decoration: BoxDecoration(
        color: AppTheme.secondary.withOpacity(0.1), borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.secondary.withOpacity(0.3))),
        child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.kitchen, size: 48, color: AppTheme.primary),
          SizedBox(height: 8),
          Text('음식 정보를 입력해주세요', style: TextStyle(color: AppTheme.textSecondary)),
        ])),
      const SizedBox(height: 20),
      TextFormField(controller: _nc,
        decoration: const InputDecoration(labelText: '음식 이름 *', prefixIcon: Icon(Icons.fastfood_outlined)),
        validator: (v) => (v == null || v.isEmpty) ? '음식 이름을 입력해주세요' : null),
      const SizedBox(height: 14),
      GestureDetector(onTap: _pickDate,
        child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(color: Colors.white,
            border: Border.all(color: const Color(0xFFE0E0E0)), borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            const Icon(Icons.calendar_today_outlined, color: AppTheme.textSecondary),
            const SizedBox(width: 12),
            Text(_expiry == null ? '소비기한 선택 *' : DateFormat('yyyy년 MM월 dd일').format(_expiry!),
              style: TextStyle(color: _expiry == null ? AppTheme.textSecondary : AppTheme.textPrimary, fontSize: 16)),
          ]))),
      const SizedBox(height: 14),
      DropdownButtonFormField<String>(value: _zone,
        decoration: const InputDecoration(labelText: '보관 위치', prefixIcon: Icon(Icons.place_outlined)),
        items: AppConstants.fridgeZones.map((z) => DropdownMenuItem(value: z, child: Text(z))).toList(),
        onChanged: (v) { if (v != null) setState(() => _zone = v); }),
      const SizedBox(height: 32),
      ElevatedButton(onPressed: _loading ? null : _save,
        child: _loading ? const SizedBox(height: 20, width: 20,
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
        : const Text('등록하기')),
    ])),
  );
}
