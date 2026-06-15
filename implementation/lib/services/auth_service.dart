import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/user_model.dart';
import 'local_storage_service.dart';

final authServiceProvider = Provider((ref) => AuthService());

final currentUserProvider = StateProvider<UserModel?>((ref) => null);

class AuthService {
  final _storage = LocalStorageService.instance;
  final _uuid = const Uuid();

  Future<UserModel> signUp({
    required String email, required String password, required String nickname,
  }) async {
    final existing = await _storage.getUser();
    if (existing != null && existing.email == email) {
      throw Exception('이미 사용 중인 이메일입니다.');
    }
    final user = UserModel(
      userId: _uuid.v4(), email: email, nickname: nickname,
      password: password, createdAt: DateTime.now(),
    );
    await _storage.saveUser(user);
    return user;
  }

  Future<UserModel> signIn({required String email, required String password}) async {
    final user = await _storage.getUser();
    if (user == null || user.email != email || user.password != password) {
      throw Exception('이메일 또는 비밀번호가 올바르지 않습니다.');
    }
    return user;
  }

  Future<void> signOut() async {}

  Future<UserModel?> getCurrentUser() => _storage.getUser();
}
