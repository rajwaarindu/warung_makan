import 'package:supabase_flutter/supabase_flutter.dart';
import '../controllers/profile_controller.dart';

class ProfileBinding {
  static ProfileController? _profileController;

  static ProfileController get controller {
    _profileController ??= ProfileController(Supabase.instance.client);
    return _profileController!;
  }
}
