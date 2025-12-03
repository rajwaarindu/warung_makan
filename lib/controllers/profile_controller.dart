import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class ProfileController {
  final SupabaseClient _client;

  ProfileController(this._client);

  Future<UserModel?> getCurrentUser() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      return null;
    }
    return UserModel.fromSupabaseUser(user);
  }

  Future<String?> updateUsername(String newUsername) async {
    final trimmed = newUsername.trim();
    if (trimmed.isEmpty) {
      return 'Username tidak boleh kosong';
    }

    final user = _client.auth.currentUser;
    if (user == null) {
      return 'User tidak ditemukan';
    }

    try {
      final currentMetadata = user.userMetadata ?? {};
      await _client.auth.updateUser(
        UserAttributes(data: {...currentMetadata, 'username': trimmed}),
      );

      final prefs = await SharedPreferences.getInstance();
      final identifier = prefs.getString('logged_in_identifier');
      if (identifier == user.email ||
          identifier == user.userMetadata?['username']) {
        await prefs.setString('logged_in_identifier', trimmed);
      }

      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Terjadi kesalahan, coba lagi';
    }
  }

  Future<String?> updateEmail(String newEmail) async {
    final trimmed = newEmail.trim();
    if (trimmed.isEmpty) {
      return 'Email tidak boleh kosong';
    }
    if (!trimmed.contains('@')) {
      return 'Email tidak valid';
    }

    final user = _client.auth.currentUser;
    if (user == null) {
      return 'User tidak ditemukan';
    }

    try {
      await _client.auth.updateUser(UserAttributes(email: trimmed));

      final prefs = await SharedPreferences.getInstance();
      final identifier = prefs.getString('logged_in_identifier');
      if (identifier == user.email) {
        await prefs.setString('logged_in_identifier', trimmed);
      }

      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Terjadi kesalahan, coba lagi';
    }
  }

  Future<String?> updatePassword(String newPassword) async {
    if (newPassword.isEmpty) {
      return 'Password tidak boleh kosong';
    }
    if (newPassword.length < 6) {
      return 'Password minimal 6 karakter';
    }

    final user = _client.auth.currentUser;
    if (user == null) {
      return 'User tidak ditemukan';
    }

    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Terjadi kesalahan, coba lagi';
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('logged_in_identifier');
    await _client.auth.signOut();
  }
}
