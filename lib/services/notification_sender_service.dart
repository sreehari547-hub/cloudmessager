import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'notification_service.dart';

class NotificationSenderService {
  static final NotificationSenderService _instance =
      NotificationSenderService._internal();
  factory NotificationSenderService() => _instance;
  NotificationSenderService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Send notification via FCM API (requires server key)
  Future<Map<String, dynamic>> sendNotificationViaFCM({
    required String fcmToken,
    required String serverKey,
    required String title,
    required String body,
  }) async {
    try {
      // For FCM v1 API, we need to use OAuth2 token
      // But for simplicity, we'll use the legacy API with server key
      final url = Uri.parse('https://fcm.googleapis.com/fcm/send');
      
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'key=$serverKey',
      };

      final bodyData = {
        'to': fcmToken,
        'notification': {
          'title': title,
          'body': body,
          'sound': 'default',
        },
        'data': {
          'click_action': 'FLUTTER_NOTIFICATION_CLICK',
        },
        'priority': 'high',
      };

      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(bodyData),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'Notification sent successfully',
          'data': responseData,
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to send notification: ${response.statusCode}',
          'error': response.body,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error sending notification: $e',
      };
    }
  }

  // Alternative: Save test notification directly to Firestore
  // This can be used for testing without server key
  // (You can set up Cloud Functions to send notifications when this document is created)
  Future<Map<String, dynamic>> saveTestNotificationToFirestore({
    required String title,
    required String body,
  }) async {
    try {
      await _firestore.collection('notifications').add({
        'title': title,
        'body': body,
        'timestamp': FieldValue.serverTimestamp(),
        'isTest': true,
      });

      return {
        'success': true,
        'message': 'Test notification saved to Firestore',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error saving test notification: $e',
      };
    }
  }

  // Send notification using FCM token from NotificationService
  Future<Map<String, dynamic>> sendTestNotification({
    required String serverKey,
    required String title,
    required String body,
  }) async {
    final notificationService = NotificationService();
    String? token = await notificationService.getFCMToken();

    if (token == null) {
      return {
        'success': false,
        'message': 'FCM token not available. Please wait for initialization.',
      };
    }

    return await sendNotificationViaFCM(
      fcmToken: token,
      serverKey: serverKey,
      title: title,
      body: body,
    );
  }
}

