import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../routes/app_routes.dart';
import '../firebase_options.dart';
import '../models/inbox_model.dart';

class PushNotificationService {
  PushNotificationService._();

  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'order_updates_njir_v1';
  static const String _channelName = 'Order Updates';
  static const String _channelDesc = 'Notifikasi perubahan status pesanan';

  // ===== Inbox FCM (in-memory) =====
  static final List<InboxNotification> _inbox = <InboxNotification>[];
  static final StreamController<InboxNotification> _inboxCtrl =
      StreamController<InboxNotification>.broadcast();

  static List<InboxNotification> get inboxSnapshot => List.unmodifiable(_inbox);
  static Stream<InboxNotification> get inboxStream => _inboxCtrl.stream;

  static void _pushToInbox(RemoteMessage message) {
    final id = message.messageId ?? '${DateTime.now().microsecondsSinceEpoch}';

    // Ambil title/body dari notification dulu, fallback ke data payload
    final n = message.notification;
    final title = (n?.title?.trim().isNotEmpty ?? false)
        ? n!.title!.trim()
        : (message.data['title']?.toString().trim().isNotEmpty ?? false)
        ? message.data['title'].toString().trim()
        : 'Notifikasi';

    final body = (n?.body?.trim().isNotEmpty ?? false)
        ? n!.body!.trim()
        : (message.data['body']?.toString().trim().isNotEmpty ?? false)
        ? message.data['body'].toString().trim()
        : '';

    // Dedupe
    if (_inbox.any((e) => e.id == id)) return;

    final item = InboxNotification(
      id: id,
      title: title,
      body: body,
      receivedAt: DateTime.now(),
      data: Map<String, dynamic>.from(message.data),
    );

    _inbox.insert(0, item);
    if (_inbox.length > 50) {
      _inbox.removeRange(50, _inbox.length);
    }

    _inboxCtrl.add(item);
  }

  static Future<void> init({
    required GlobalKey<NavigatorState> navigatorKey,
  }) async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _local.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (_) {
        navigatorKey.currentState?.pushNamed(AppRoutes.notification);
      },
    );

    final androidPlugin = _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();

      final channel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDesc,
        importance: Importance.high,
        playSound: true,
        sound: const RawResourceAndroidNotificationSound('njir'),
      );

      await androidPlugin.createNotificationChannel(channel);
    }

    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      _pushToInbox(message);

      final n = message.notification;
      final title =
          n?.title ?? message.data['title']?.toString() ?? 'Notifikasi';
      final body = n?.body ?? message.data['body']?.toString() ?? '';

      if ((title).trim().isEmpty && (body).trim().isEmpty) return;

      await showLocal(title: title, body: body);
    });

    // Tap notifikasi saat app di background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _pushToInbox(message);
      navigatorKey.currentState?.pushNamed(AppRoutes.notification);
    });

    // App dibuka dari kondisi terminated
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) {
      _pushToInbox(initial);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigatorKey.currentState?.pushNamed(AppRoutes.notification);
      });
    }
  }

  static Future<void> showLocal({
    required String title,
    required String body,
  }) async {
    await _local.show(
      // Jangan dibagi 1000 biar tidak bentrok kalau notif datang cepat
      DateTime.now().millisecondsSinceEpoch,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          sound: RawResourceAndroidNotificationSound('njir'),
        ),
      ),
    );
  }
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}
