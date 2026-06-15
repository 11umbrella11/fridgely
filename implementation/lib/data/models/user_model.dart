class UserModel {
  final String userId;
  final String email;
  final String nickname;
  final String password;
  final DateTime createdAt;

  const UserModel({
    required this.userId, required this.email,
    required this.nickname, required this.password,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'userId': userId, 'email': email, 'nickname': nickname,
    'password': password, 'createdAt': createdAt.toIso8601String(),
  };

  factory UserModel.fromMap(Map<String, dynamic> m) => UserModel(
    userId: m['userId'], email: m['email'], nickname: m['nickname'],
    password: m['password'], createdAt: DateTime.parse(m['createdAt']),
  );
}
