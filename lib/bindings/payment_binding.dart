import '../controllers/payment_controller.dart';

class PaymentBinding {
  static PaymentController? _paymentController;

  static PaymentController get controller {
    _paymentController ??= PaymentController();
    return _paymentController!;
  }
}
