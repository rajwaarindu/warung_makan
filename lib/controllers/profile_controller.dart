import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class ProfileController {
  final Box _usersBox;

  ProfileController(this._usersBox);

  Future<MapEntry<dynamic, UserModel>?> _getCurrentUserEntry() async {
    final prefs = await SharedPreferences.getInstance();
    final identifier = prefs.getString('logged_in_identifier');
    if (identifier == null || identifier.isEmpty) {
      return null;
    }
    for (var key in _usersBox.keys) {
      final value = _usersBox.get(key);
      if (value is Map) {
        final user = UserModel.fromMap(value);
        if (user.username == identifier || user.email == identifier) {
          return MapEntry(key, user);
        }
      }
    }
    return null;
  }

  Future<UserModel?> getCurrentUser() async {
    final entry = await _getCurrentUserEntry();
    return entry?.value;
  }

  Future<String?> updateUsername(String newUsername) async {
    final trimmed = newUsername.trim();
    if (trimmed.isEmpty) {
      return 'Username tidak boleh kosong';
    }

    final entry = await _getCurrentUserEntry();
    if (entry == null) {
      return 'User tidak ditemukan';
    }

    final currentUser = entry.value;

    if (trimmed == currentUser.username) {
      return null;
    }

    for (var value in _usersBox.values) {
      if (value is Map) {
        final user = UserModel.fromMap(value);
        if (user.id != currentUser.id && user.username == trimmed) {
          return 'Username sudah digunakan';
        }
      }
    }

    final updatedUser = UserModel(
      id: currentUser.id,
      username: trimmed,
      email: currentUser.email,
      password: currentUser.password,
    );

    await _usersBox.put(entry.key, updatedUser.toMap());

    final prefs = await SharedPreferences.getInstance();
    final identifier = prefs.getString('logged_in_identifier');
    if (identifier == currentUser.username) {
      await prefs.setString('logged_in_identifier', trimmed);
    }

    return null;
  }

  Future<String?> updateEmail(String newEmail) async {
    final trimmed = newEmail.trim();
    if (trimmed.isEmpty) {
      return 'Email tidak boleh kosong';
    }
    if (!trimmed.contains('@')) {
      return 'Email tidak valid';
    }

    final entry = await _getCurrentUserEntry();
    if (entry == null) {
      return 'User tidak ditemukan';
    }

    final currentUser = entry.value;

    if (trimmed == currentUser.email) {
      return null;
    }

    for (var value in _usersBox.values) {
      if (value is Map) {
        final user = UserModel.fromMap(value);
        if (user.id != currentUser.id && user.email == trimmed) {
          return 'Email sudah digunakan';
        }
      }
    }

    final updatedUser = UserModel(
      id: currentUser.id,
      username: currentUser.username,
      email: trimmed,
      password: currentUser.password,
    );

    await _usersBox.put(entry.key, updatedUser.toMap());

    final prefs = await SharedPreferences.getInstance();
    final identifier = prefs.getString('logged_in_identifier');
    if (identifier == currentUser.email) {
      await prefs.setString('logged_in_identifier', trimmed);
    }

    return null;
  }

  Future<String?> updatePassword(String newPassword) async {
    if (newPassword.isEmpty) {
      return 'Password tidak boleh kosong';
    }
    if (newPassword.length < 6) {
      return 'Password minimal 6 karakter';
    }

    final entry = await _getCurrentUserEntry();
    if (entry == null) {
      return 'User tidak ditemukan';
    }

    final currentUser = entry.value;

    final updatedUser = UserModel(
      id: currentUser.id,
      username: currentUser.username,
      email: currentUser.email,
      password: newPassword,
    );

    await _usersBox.put(entry.key, updatedUser.toMap());

    return null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('logged_in_identifier');
  }
}
