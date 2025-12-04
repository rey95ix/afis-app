import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Handler para mensajes en background (debe ser top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('Mensaje en background: ${message.messageId}');
}

/// Servicio singleton para manejar notificaciones push con Firebase Cloud Messaging
class NotificationService {
  NotificationService._();
  static final NotificationService _instance = NotificationService._();
  static NotificationService get instance => _instance;

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// Canal de notificaciones para Android
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'afis_channel',
    'AFIS Notificaciones',
    description: 'Notificaciones de la aplicacion AFIS',
    importance: Importance.high,
  );

  /// Token FCM actual
  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  /// Inicializa el servicio de notificaciones
  Future<void> initialize() async {
    // Solicitar permisos
    await _requestPermissions();

    // Configurar notificaciones locales
    await _setupLocalNotifications();

    // Obtener y guardar token
    await _getToken();

    // Escuchar cambios de token
    _messaging.onTokenRefresh.listen((token) {
      _fcmToken = token;
      debugPrint('FCM Token actualizado: $token');
      // TODO: Enviar nuevo token al backend
    });

    // Escuchar mensajes en foreground
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Configurar click en notificacion cuando la app esta en background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationClick);

    // Verificar si la app fue abierta desde una notificacion
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationClick(initialMessage);
    }
  }

  /// Solicita permisos de notificacion
  Future<void> _requestPermissions() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    debugPrint('Permiso de notificaciones: ${settings.authorizationStatus}');
  }

  /// Configura las notificaciones locales
  Future<void> _setupLocalNotifications() async {
    // Configuracion Android
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // Configuracion iOS
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    // Crear canal de notificaciones en Android
    if (Platform.isAndroid) {
      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);
    }
  }

  /// Obtiene el token FCM
  Future<void> _getToken() async {
    try {
      _fcmToken = await _messaging.getToken();
      debugPrint('FCM Token: $_fcmToken');
      // TODO: Enviar token al backend para notificaciones dirigidas
    } catch (e) {
      debugPrint('Error obteniendo FCM token: $e');
    }
  }

  /// Maneja mensajes recibidos cuando la app esta en foreground
  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    debugPrint('Mensaje en foreground: ${message.messageId}');

    final notification = message.notification;
    if (notification != null) {
      // Mostrar notificacion local
      await _showLocalNotification(
        title: notification.title ?? 'AFIS',
        body: notification.body ?? '',
        payload: message.data.toString(),
      );
    }
  }

  /// Muestra una notificacion local
  Future<void> _showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'afis_channel',
      'AFIS Notificaciones',
      channelDescription: 'Notificaciones de la aplicacion AFIS',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      details,
      payload: payload,
    );
  }

  /// Maneja el click en una notificacion
  void _handleNotificationClick(RemoteMessage message) {
    debugPrint('Notificacion clickeada: ${message.data}');
    // TODO: Navegar a la pantalla correspondiente segun los datos
  }

  /// Callback cuando se responde a una notificacion local
  void _onNotificationResponse(NotificationResponse response) {
    debugPrint('Notificacion local clickeada: ${response.payload}');
    // TODO: Navegar a la pantalla correspondiente
  }

  /// Suscribirse a un topic
  Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
    debugPrint('Suscrito a topic: $topic');
  }

  /// Desuscribirse de un topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
    debugPrint('Desuscrito de topic: $topic');
  }
}
