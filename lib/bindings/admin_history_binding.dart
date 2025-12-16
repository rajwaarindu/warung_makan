import 'package:get/get.dart';
import '../controllers/admin_history_controller.dart';

class AdminHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminHistoryController>(() => AdminHistoryController());
  }
}
