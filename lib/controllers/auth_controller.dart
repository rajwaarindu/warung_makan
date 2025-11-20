import 'package:hive/hive.dart';
import '../models/user_model.dart';

class AuthController {
  final Box _usersBox;

  AuthController(this._usersBox);

  Future<String?> register(String username, String email, String password) async {
    final trimmedUsername = username.trim();
    final trimmedEmail = email.trim();

    if (trimmedUsername.isEmpty || trimmedEmail.isEmpty || password.isEmpty) {
      return 'Semua field wajib diisi';
    }

    if (password.length < 6) {
      return 'Password minimal 6 karakter';
    }

    for (var value in _usersBox.values) {
      if (value is Map) {
        final user = UserModel.fromMap(value);
        if (user.username == trimmedUsername) {
          return 'Username sudah digunakan';
        }
        if (user.email == trimmedEmail) {
          return 'Email sudah digunakan';
        }
      }
    }

    final id = _usersBox.length + 1;

    final newUser = UserModel(
      id: id,
      username: trimmedUsername,
      email: trimmedEmail,
      password: password,
    );

    await _usersBox.put(id, newUser.toMap());
    return null;
  }

  Future<UserModel?> login(String identifier, String password) async {
    final trimmedIdentifier = identifier.trim();

    if (trimmedIdentifier.isEmpty || password.isEmpty) {
      return null;
    }

    for (var value in _usersBox.values) {
      if (value is Map) {
        final user = UserModel.fromMap(value);
        if ((user.username == trimmedIdentifier || user.email == trimmedIdentifier) && user.password == password) {
          return user;
        }
      }
    }

    return null;
  }
}
