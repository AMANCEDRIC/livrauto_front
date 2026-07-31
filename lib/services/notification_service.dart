import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:livrauto/core/globals.dart';
import 'package:livrauto/services/api_service.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're going to use other Firebase services in the background, such as Firestore,
  // make sure you call `await Firebase.initializeApp()` before using other Firebase services.
  debugPrint("Handling a background message: ${message.messageId}");
}

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final ApiService _api;

  NotificationService({ApiService? api}) : _api = api ?? ApiService();

  Future<void> init() async {
    // Demander les permissions (surtout pour iOS et Web)
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('User granted permission');
      
      // Configuration des messages en background
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      // Écoute des messages en foreground
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('Got a message whilst in the foreground!');
        debugPrint('Message data: ${message.data}');

        if (message.notification != null) {
          debugPrint('Message also contained a notification: ${message.notification!.title}');
          
          // Affichage visuel dans l'application avec la clé globale
          final snackBar = SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.notification!.title ?? 'Nouvelle notification', 
                  style: const TextStyle(fontWeight: FontWeight.bold)
                ),
                Text(message.notification!.body ?? ''),
              ],
            ),
            backgroundColor: Colors.blueAccent,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
          );
          
          globalScaffoldMessengerKey.currentState?.showSnackBar(snackBar);
        }
      });
      
      // Récupérer et envoyer le token
      await sendTokenToBackend();

      // Écouter le rafraîchissement du token
      _messaging.onTokenRefresh.listen((newToken) {
        _sendToken(newToken);
      });

    } else {
      debugPrint('User declined or has not accepted permission');
    }
  }

  Future<void> sendTokenToBackend() async {
    try {
      String? token = await _messaging.getToken();
      if (token != null) {
        await _sendToken(token);
      }
    } catch (e) {
      debugPrint("Erreur lors de la récupération du token FCM: $e");
    }
  }

  Future<void> _sendToken(String token) async {
    try {
      await _api.put('/api/profile/fcm-token', data: {
        'fcmToken': token
      });
      debugPrint("Token FCM mis à jour sur le backend : $token");
    } catch (e) {
      debugPrint("Échec de la mise à jour du token FCM sur le backend: $e");
    }
  }
}
