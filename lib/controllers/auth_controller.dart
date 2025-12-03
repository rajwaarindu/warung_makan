import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import 'admin_controller.dart';

class AuthController {
  final SupabaseClient _client;

  AuthController(this._client);

  Future<String?> register(
      String username,
      String email,
      String password,
      ) async {
    final trimmedUsername = username.trim();
    final trimmedEmail = email.trim();

    if (trimmedUsername.isEmpty || trimmedEmail.isEmpty || password.isEmpty) {
      return 'Semua field wajib diisi';
    }

    if (password.length < 6) {
      return 'Password minimal 6 karakter';
    }

    try {
      final response = await _client.auth.signUp(
        email: trimmedEmail,
        password: password,
        data: {'username': trimmedUsername},
      );

      final user = response.user;
      if (user != null) {
        await _client.from('profiles').insert({
          'id': user.id,
          'username': trimmedUsername,
          'email': trimmedEmail,
        });
      }

      return null;
    } on AuthException catch (e) {
      if (e.message.toLowerCase().contains('user already registered')) {
        return 'Email sudah digunakan';
      }
      return e.message;
    } catch (_) {
      return 'Terjadi kesalahan, coba lagi';
    }
  }

  Future<UserModel?> login(String identifier, String password) async {
    final trimmedIdentifier = identifier.trim();

    if (trimmedIdentifier ==
        AdminController.adminEmail &&
        password == AdminController.adminPassword) {
      AdminController.isAdminLoggedIn = true;
      return UserModel(
        id: 'admin-local',
        username: 'Admin',
        email: AdminController.adminEmail,
      );
    }

    if (trimmedIdentifier.isEmpty || password.isEmpty) {
      return null;
    }

    try {
      String emailForLogin = trimmedIdentifier;

      if (!trimmedIdentifier.contains('@')) {
        final profile = await _client
            .from('profiles')
            .select('email')
            .eq('username', trimmedIdentifier)
            .maybeSingle();

        if (profile == null || profile['email'] == null) {
          return null;
        }

        emailForLogin = profile['email'] as String;
      }

      final response = await _client.auth.signInWithPassword(
        email: emailForLogin,
        password: password,
      );
      final user = response.user;
      if (user == null) {
        return null;
      }
      return UserModel.fromSupabaseUser(user);
    } on AuthException catch (_) {
      return null;
    } catch (_) {
      return null;
    }
  }
}
