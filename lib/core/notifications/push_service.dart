import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../config/api_routes.dart';
import '../network/api_client.dart';
import '../utils/app_events.dart';

/// Firebase Cloud Messaging.
///
/// * App closed or in the background: Android shows the push by itself.
/// * App open: we refresh the notification list, which shows the in-app pop-up.
///
/// Push is an extra. If Firebase is unavailable, errors are only logged and the
/// app keeps working with in-app notifications.
class PushService {
  PushService(this._api, this._events);

  final ApiClient _api;
  final AppEvents _events;

  bool _ready = false;
  bool _loggedIn = false;

  /// Called when the user taps a push while the app is in the background.
  void Function(String? type, String? relatedEntityId)? onOpened;

  Future<void> init() async {
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onMessage.listen((_) => _events.emit(AppEvent.notifications));
      FirebaseMessaging.onMessageOpenedApp.listen((m) {
        _events.emit(AppEvent.notifications);
        onOpened?.call(m.data['type'] as String?, m.data['relatedEntityId'] as String?);
      });
      FirebaseMessaging.instance.onTokenRefresh.listen((token) {
        if (_loggedIn) _sendToken(token);
      });
      _ready = true;
    } catch (e) {
      debugPrint('Push setup failed: $e');
    }
  }

  /// After login: tell the server which phone belongs to this user.
  Future<void> register() async {
    _loggedIn = true;
    if (!_ready) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _sendToken(token);
      await FirebaseMessaging.instance.requestPermission();
    } catch (e) {
      debugPrint('Push registration failed: $e');
    }
  }

  /// After logout: drop the token so this phone stops getting that user's pushes.
  Future<void> unregister() async {
    if (!_loggedIn) return;
    _loggedIn = false;
    if (!_ready) return;
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (e) {
      debugPrint('Push removal failed: $e');
    }
  }

  Future<void> _sendToken(String token) async {
    try {
      await _api.post(ApiRoutes.devices, data: {'token': token, 'platform': 'android'});
      debugPrint('Push: this phone is registered');
    } catch (e) {
      debugPrint('Push token was not saved: $e');
    }
  }
}
