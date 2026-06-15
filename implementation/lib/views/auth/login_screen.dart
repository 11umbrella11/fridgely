import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../services/auth_service.dart';
import '../../viewmodels/fridge_viewmodel.dart';
import '../../core/theme/app_theme.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override ConsumerState<LoginScreen> createState() => _State();
}
class _State extends ConsumerState<LoginScreen> {
  final _fk = GlobalKey<FormState>();
  final _ec = TextEditingController();
  final _pc = TextEditingController();
  bool _loading = false, _obs = true;

  @override void dispose() { _ec.dispose(); _pc.dispose(); super.dispose(); }

  Future<void> _login() async {
    if (!_fk.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final user = await ref.read(authServiceProvider).signIn(email: _ec.text.trim(), password: _pc.text);
      ref.read(currentUserIdProvider.notifier).state = user.userId;
      await ref.read(foodsProvider.notifier).reload();
      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: AppTheme.error));
    } finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(28),
      child: Form(key: _fk, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(width: 88, height: 88,
          decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(22)),
          child: const Icon(Icons.kitchen, color: Colors.white, size: 50)),
        const SizedBox(height: 18),
        const Text('Fridging', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
        const Text('나의 냉장고를 스마트하게', style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
        const SizedBox(height: 40),
        TextFormField(controller: _ec, keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: '이메일', prefixIcon: Icon(Icons.email_outlined)),
          validator: (v) => (v == null || !v.contains('@')) ? '올바른 이메일을 입력해주세요' : null),
        const SizedBox(height: 14),
        TextFormField(controller: _pc, obscureText: _obs,
          decoration: InputDecoration(labelText: '비밀번호', prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(icon: Icon(_obs ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => _obs = !_obs))),
          validator: (v) => (v == null || v.length < 6) ? '6자 이상 입력해주세요' : null),
        const SizedBox(height: 28),
        ElevatedButton(onPressed: _loading ? null : _login,
          child: _loading ? const SizedBox(height: 20, width: 20,
            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : const Text('로그인')),
        const SizedBox(height: 14),
        TextButton(onPressed: () => context.push('/signup'), child: const Text('계정이 없으신가요? 회원가입')),
        const SizedBox(height: 8),
        // 테스트용 빠른 로그인
        OutlinedButton(onPressed: () async {
          _ec.text = 'test@fridging.com'; _pc.text = 'test1234';
          await _login();
        }, child: const Text('🧪 테스트 계정으로 시작')),
      ])))),
  );
}
