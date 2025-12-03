import 'package:supabase_flutter/supabase_flutter.dart';

class UserModel {
  final String id;
  final String username;
  final String email;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
  });

  factory UserModel.fromSupabaseUser(User user) {
    final email = user.email ?? '';
    final metadata = user.userMetadata ?? {};
    final username = metadata['username'] as String? ?? '';
    return UserModel(
      id: user.id,
      username: username,
      email: email,
    );
  }
}
