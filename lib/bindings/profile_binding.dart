import 'package:hive/hive.dart';
import '../controllers/profile_controller.dart';

class ProfileBinding {
  static ProfileController? _profileController;

  static ProfileController get controller {
    _profileController ??= ProfileController(Hive.box('users_box'));
    return _profileController!;
  }
}
