import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Request notification permission
  Future<void> requestPermission() async {
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    print('User granted permission: ${settings.authorizationStatus}');
  }

  String? _fcmToken;

  // Get current FCM token
  Future<String?> getFCMToken() async {
    _fcmToken = await _firebaseMessaging.getToken();
    return _fcmToken;
  }

  // Get stored FCM token (without refresh)
  String? get storedFCMToken => _fcmToken;

  // Initialize notification service
  Future<String?> initialize() async {
    // Request permission
    await requestPermission();

    // Get FCM token
    _fcmToken = await _firebaseMessaging.getToken();
    print('FCM Token: $_fcmToken');

    // Handle foreground messages (when app is open)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Got a message whilst in the foreground!');
      print('Message data: ${message.data}');
      
      if (message.notification != null) {
        print('Message also contained a notification: ${message.notification}');
        _handleForegroundMessage(message);
      }
    });

    // Handle background messages (when app is in background and user taps notification)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('A new onMessageOpenedApp event was published!');
      print('Message data: ${message.data}');
      
      if (message.notification != null) {
        _handleBackgroundMessage(message);
      }
    });

    // Check if app was opened from a terminated state
    RemoteMessage? initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      print('App opened from terminated state');
      if (initialMessage.notification != null) {
        _handleBackgroundMessage(initialMessage);
      }
    }

    return _fcmToken;
  }

  // Handle foreground message (when app is open)
  void _handleForegroundMessage(RemoteMessage message) {
    String title = message.notification?.title ?? 'No Title';
    String body = message.notification?.body ?? 'No Body';
    
    saveMessageToFirestore(title, body);
  }

  // Handle background message (when app is in background or terminated)
  void _handleBackgroundMessage(RemoteMessage message) {
    String title = message.notification?.title ?? 'No Title';
    String body = message.notification?.body ?? 'No Body';
    
    saveMessageToFirestore(title, body);
  }

  // Save message to Firestore
  Future<void> saveMessageToFirestore(String title, String body) async {
    try {
      await _firestore.collection('notifications').add({
        'title': title,
        'body': body,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print('Notification saved to Firestore: $title');
    } catch (e) {
      print('Error saving notification to Firestore: $e');
    }
  }
}

// Top-level function for background message handler
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Handling a background message: ${message.messageId}');
  
  if (message.notification != null) {
    String title = message.notification?.title ?? 'No Title';
    String body = message.notification?.body ?? 'No Body';
    
    // Initialize Firestore in background handler
    await FirebaseFirestore.instance.collection('notifications').add({
      'title': title,
      'body': body,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}

