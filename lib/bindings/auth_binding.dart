import 'package:supabase_flutter/supabase_flutter.dart';
import '../controllers/auth_controller.dart';

class AuthBinding {
  static AuthController? _authController;

  static AuthController get controller {
    _authController ??= AuthController(Supabase.instance.client);
    return _authController!;
  }
}
