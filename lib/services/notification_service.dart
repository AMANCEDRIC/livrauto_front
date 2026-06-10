/// Service de notifications push (Firebase Messaging).
///
/// À brancher lors de l'intégration Firebase :
/// - firebase_core
/// - firebase_messaging
/// - configuration Android (google-services.json) et iOS
class NotificationService {
  Future<void> init() async {
    // TODO: FirebaseMessaging.instance.requestPermission();
    // TODO: écouter FirebaseMessaging.onMessage / onMessageOpenedApp
  }

  Future<String?> getDeviceToken() async {
    // TODO: return FirebaseMessaging.instance.getToken();
    return null;
  }

  Future<void> subscribeToUserTopics({
    required String userId,
    required String role,
  }) async {
    // TODO: topics patronne / livreur pour notifications paiement & missions
  }
}
