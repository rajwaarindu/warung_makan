import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';
import './services/push_notification_service.dart';
import './services/order_realtime_notification_service.dart';
import 'package:get_storage/get_storage.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';
import '/controllers/admin_controller.dart';

import 'models/cart_model.dart';
import 'models/food_model.dart';
import 'routes/app_routes.dart';
import 'routes/app_pages.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await dotenv.load(fileName: ".env");
  await Hive.initFlutter();
  Hive.registerAdapter(FoodAdapter());
  await Hive.openBox<Food>('foodsBox');

  final box = Hive.box<Food>('foodsBox');
  if (box.isEmpty && Food.sampleData.isNotEmpty) {
    box.addAll(Food.sampleData);
  }

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  final prefs = await SharedPreferences.getInstance();
  final isAdminLoggedIn = prefs.getBool('is_admin_logged_in') ?? false;
  AdminController.isAdminLoggedIn = isAdminLoggedIn;
  final hasSupabaseSession = Supabase.instance.client.auth.currentSession != null;

  final initialRoute = isAdminLoggedIn
      ? AppRoutes.admin
      : (hasSupabaseSession ? AppRoutes.root : AppRoutes.landing);

  await PushNotificationService.init(navigatorKey: navigatorKey);
  await OrderRealtimeNotificationService.init();
  
  await GetStorage.init();

  runApp(MyApp(initialRoute: initialRoute));
  unawaited(_initNotificationsSafely());
unawaited(_logFcmTokenSafely());
}

Future<void> _initNotificationsSafely() async {
  try {
    await PushNotificationService.init(navigatorKey: navigatorKey);
  } catch (e, s) {
    debugPrint('PushNotificationService init gagal: $e');
    debugPrintStack(stackTrace: s);
  }

  try {
    await OrderRealtimeNotificationService.init();
  } catch (e, s) {
    debugPrint('OrderRealtimeNotificationService init gagal: $e');
    debugPrintStack(stackTrace: s);
  }
}

Future<void> _logFcmTokenSafely() async {
  try {
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    final token = await FirebaseMessaging.instance.getToken();

    debugPrint('FCM_PERMISSION=${settings.authorizationStatus}');
    debugPrint('FCM_TOKEN=$token');

    FirebaseMessaging.instance.onTokenRefresh.listen((t) {
      debugPrint('FCM_TOKEN_REFRESH=$t');
    });
  } catch (e, s) {
    debugPrint('FCM token gagal diambil, app tetap jalan: $e');
    debugPrintStack(stackTrace: s);
  }
}

Future<void> _logFcmToken() async {
  final settings = await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  final token = await FirebaseMessaging.instance.getToken();
  debugPrint('FCM_PERMISSION=${settings.authorizationStatus}');
  debugPrint('FCM_TOKEN=$token');

  FirebaseMessaging.instance.onTokenRefresh.listen((t) {
    debugPrint('FCM_TOKEN_REFRESH=$t');
  });
}


class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CartModel(),
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: 'Warung Makan',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xFF8B0000),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF8B0000),
            foregroundColor: Colors.white,
          ),
        ),
        initialRoute: initialRoute,
        routes: AppPages.routes,
        builder: (context, child) {
          return ConnectivityHandler(
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}

class ConnectivityHandler extends StatefulWidget {
  final Widget child;

  const ConnectivityHandler({super.key, required this.child});

  @override
  State<ConnectivityHandler> createState() => _ConnectivityHandlerState();
}

class _ConnectivityHandlerState extends State<ConnectivityHandler> {
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _dialogShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkInitialConnection();
    });
    _subscription =
        Connectivity().onConnectivityChanged.listen(_handleConnectivityChange);
  }

  Future<void> _checkInitialConnection() async {
    final results = await Connectivity().checkConnectivity();
    final hasConnection =
    results.any((result) => result != ConnectivityResult.none);
    if (!hasConnection) {
      _showNoConnectionDialog();
    }
  }

  void _handleConnectivityChange(List<ConnectivityResult> results) {
    final hasConnection =
    results.any((result) => result != ConnectivityResult.none);
    if (!hasConnection) {
      _showNoConnectionDialog();
    }
  }

  Future<void> _showNoConnectionDialog() async {
    if (_dialogShown) {
      return;
    }

    final ctx = navigatorKey.currentContext;
    if (ctx == null) {
      return;
    }

    _dialogShown = true;

    await showDialog<void>(
      context: ctx,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF8B0000),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          title: Row(
            children: const [
              Icon(
                Icons.wifi_off_rounded,
                color: Colors.white,
                size: 32,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Koneksi Terputus',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Aplikasi Warung Makan membutuhkan koneksi internet untuk berjalan dengan baik.\n'
                    'Hidupkan Wi-Fi atau data seluler, lalu tekan tombol di bawah.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final results = await Connectivity().checkConnectivity();
                    final hasConnection =
                    results.any((result) => result != ConnectivityResult.none);
                    if (hasConnection) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF8B0000),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(
                    Icons.refresh_rounded,
                    size: 20,
                  ),
                  label: const Text(
                    'Muat Ulang',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pastikan sinyal stabil sebelum melanjutkan.',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      },
    );

    _dialogShown = false;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
