import 'package:hive/hive.dart';
import '../controllers/auth_controller.dart';

class AuthBinding {
  static AuthController? _authController;

  static AuthController get controller {
    _authController ??= AuthController(Hive.box('users_box'));
    return _authController!;
  }
}
