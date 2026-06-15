import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../services/auth_service.dart';
import '../../viewmodels/fridge_viewmodel.dart';
import '../../core/theme/app_theme.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});
  @override ConsumerState<SignUpScreen> createState() => _State();
}
class _State extends ConsumerState<SignUpScreen> {
  final _fk = GlobalKey<FormState>();
  final _nc = TextEditingController();
  final _ec = TextEditingController();
  final _pc = TextEditingController();
  bool _loading = false, _obs = true;

  @override void dispose() { _nc.dispose(); _ec.dispose(); _pc.dispose(); super.dispose(); }

  Future<void> _signUp() async {
    if (!_fk.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final user = await ref.read(authServiceProvider).signUp(
        email: _ec.text.trim(), password: _pc.text, nickname: _nc.text.trim());
      ref.read(currentUserIdProvider.notifier).state = user.userId;
      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: AppTheme.error));
    } finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('회원가입')),
    body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(24),
      child: Form(key: _fk, child: Column(children: [
        const SizedBox(height: 20),
        TextFormField(controller: _nc,
          decoration: const InputDecoration(labelText: '닉네임', prefixIcon: Icon(Icons.person_outline)),
          validator: (v) => (v == null || v.isEmpty) ? '닉네임을 입력해주세요' : null),
        const SizedBox(height: 14),
        TextFormField(controller: _ec, keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: '이메일', prefixIcon: Icon(Icons.email_outlined)),
          validator: (v) => (v == null || !v.contains('@')) ? '올바른 이메일을 입력해주세요' : null),
        const SizedBox(height: 14),
        TextFormField(controller: _pc, obscureText: _obs,
          decoration: InputDecoration(labelText: '비밀번호 (6자 이상)', prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(icon: Icon(_obs ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => _obs = !_obs))),
          validator: (v) => (v == null || v.length < 6) ? '6자 이상 입력해주세요' : null),
        const SizedBox(height: 32),
        ElevatedButton(onPressed: _loading ? null : _signUp,
          child: _loading ? const SizedBox(height: 20, width: 20,
            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : const Text('회원가입')),
        const SizedBox(height: 14),
        TextButton(onPressed: () => context.pop(), child: const Text('이미 계정이 있으신가요? 로그인')),
      ])))),
  );
}
