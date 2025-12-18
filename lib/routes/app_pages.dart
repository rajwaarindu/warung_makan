import 'package:flutter/material.dart';

import '../pages/landing_page.dart';
import '../pages/login_page.dart';
import '../pages/register_page.dart';
import '../screens/root_screen.dart';
import '../pages/cart_page.dart';
import '../pages/payment_page.dart';
import '../pages/profile_page.dart';
import '../pages/admin_page.dart';
import '../pages/notif_page.dart'; 
import '../bindings/notif_binding.dart';
import 'app_routes.dart';

class AppPages {
  static final Map<String, WidgetBuilder> routes = {
    AppRoutes.landing: (context) => const LandingPage(),
    AppRoutes.login: (context) => const LoginPage(),
    AppRoutes.register: (context) => const RegisterPage(),
    AppRoutes.root: (context) => const RootScreen(),
    AppRoutes.cart: (context) => const CartPage(),
    AppRoutes.payment: (context) => const PaymentPage(),
    AppRoutes.profile: (context) => const ProfilePage(),
    AppRoutes.admin: (context) => const AdminPage(),
    AppRoutes.notification: (_) {
          NotifBinding().dependencies();
          return const NotifPage();
        },
  };
}
