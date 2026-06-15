import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../viewmodels/recipe_viewmodel.dart';
import '../../core/theme/app_theme.dart';

class RecipeEditScreen extends ConsumerStatefulWidget {
  final String? recipeId;
  const RecipeEditScreen({super.key, this.recipeId});
  @override ConsumerState<RecipeEditScreen> createState() => _State();
}
class _State extends ConsumerState<RecipeEditScreen> {
  final _fk = GlobalKey<FormState>();
  final _tc = TextEditingController();
  final _ic = TextEditingController();
  final _sc = TextEditingController();
  List<String> _ings = [], _steps = [];
  bool _init = false, _loading = false;

  @override void dispose() { _tc.dispose(); _ic.dispose(); _sc.dispose(); super.dispose(); }

  void _tryInit() {
    if (_init || widget.recipeId == null || widget.recipeId == 'new') { _init = true; return; }
    final recipes = ref.read(recipesProvider);
    final r = recipes.where((r) => r.recipeId == widget.recipeId).firstOrNull;
    if (r != null) { _tc.text = r.title; _ings = List.from(r.ingredients); _steps = List.from(r.steps); }
    _init = true;
  }

  void _addIng()  { final v = _ic.text.trim(); if (v.isNotEmpty) { setState(() { _ings.add(v); _ic.clear(); }); } }
  void _addStep() { final v = _sc.text.trim(); if (v.isNotEmpty) { setState(() { _steps.add(v); _sc.clear(); }); } }

  Future<void> _save() async {
    if (!_fk.currentState!.validate()) return;
    if (_ings.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('재료를 입력해주세요'))); return; }
    if (_steps.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('조리법을 입력해주세요'))); return; }
    setState(() => _loading = true);
    final vm = ref.read(recipesProvider.notifier);
    final isNew = widget.recipeId == null || widget.recipeId == 'new';
    if (isNew) {
      await vm.addRecipe(title: _tc.text.trim(), ingredients: _ings, steps: _steps);
    } else {
      final r = ref.read(recipesProvider).where((r) => r.recipeId == widget.recipeId).firstOrNull;
      if (r != null) await vm.editRecipe(r.copyWith(title: _tc.text.trim(), ingredients: _ings, steps: _steps));
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(isNew ? '레시피가 등록되었어요! 🎉' : '수정 완료!'), backgroundColor: AppTheme.primary));
      context.pop();
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    _tryInit();
    final isNew = widget.recipeId == null || widget.recipeId == 'new';
    return Scaffold(
      appBar: AppBar(title: Text(isNew ? '레시피 등록' : '레시피 수정')),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : Form(key: _fk, child: ListView(padding: const EdgeInsets.all(20), children: [
          TextFormField(controller: _tc,
            decoration: const InputDecoration(labelText: '레시피 이름 *', prefixIcon: Icon(Icons.restaurant_menu_outlined)),
            validator: (v) => (v == null || v.isEmpty) ? '레시피 이름을 입력해주세요' : null),
          const SizedBox(height: 24),
          _title('🥦 재료'),
          ..._ings.asMap().entries.map((e) => ListTile(dense: true,
            leading: const Icon(Icons.fiber_manual_record, size: 10, color: AppTheme.primary),
            title: Text(e.value),
            trailing: IconButton(icon: const Icon(Icons.close, size: 18),
              onPressed: () => setState(() => _ings.removeAt(e.key))))),
          Row(children: [
            Expanded(child: TextFormField(controller: _ic, decoration: const InputDecoration(hintText: '재료 입력 (예: 계란)'),
              onFieldSubmitted: (_) => _addIng())),
            const SizedBox(width: 8),
            IconButton(onPressed: _addIng, icon: const Icon(Icons.add_circle, color: AppTheme.primary, size: 32)),
          ]),
          const SizedBox(height: 20),
          _title('👨‍🍳 조리법'),
          ..._steps.asMap().entries.map((e) => ListTile(dense: true,
            leading: CircleAvatar(radius: 12, backgroundColor: AppTheme.primary,
              child: Text('${e.key+1}', style: const TextStyle(color: Colors.white, fontSize: 11))),
            title: Text(e.value),
            trailing: IconButton(icon: const Icon(Icons.close, size: 18),
              onPressed: () => setState(() => _steps.removeAt(e.key))))),
          Row(children: [
            Expanded(child: TextFormField(controller: _sc, maxLines: 2,
              decoration: const InputDecoration(hintText: '조리 단계 입력'),
              onFieldSubmitted: (_) => _addStep())),
            const SizedBox(width: 8),
            IconButton(onPressed: _addStep, icon: const Icon(Icons.add_circle, color: AppTheme.primary, size: 32)),
          ]),
          const SizedBox(height: 32),
          ElevatedButton(onPressed: _loading ? null : _save, child: Text(isNew ? '등록하기' : '수정 완료')),
        ])),
    );
  }

  Widget _title(String t) => Padding(padding: const EdgeInsets.only(bottom: 8),
    child: Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)));
}
