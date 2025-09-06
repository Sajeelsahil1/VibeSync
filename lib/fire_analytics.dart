import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  /// Logs any custom event with parameters
  static Future<void> logEvent(
    String eventName, {
    Map<String, Object>? parameters,
  }) async {
    await _analytics.logEvent(name: eventName, parameters: parameters);
  }

  /// Logs when the app is opened
  static Future<void> logAppOpen() async {
    await _analytics.logAppOpen();
  }

  /// Example for screen tracking
  static Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(
      screenName: screenName,
      screenClass: screenName,
    );
  }

  /// Example for login event
  static Future<void> logLogin(String method) async {
    await _analytics.logLogin(loginMethod: method);
  }

  /// Example for sign-up event
  static Future<void> logSignUp(String method) async {
    await _analytics.logSignUp(signUpMethod: method);
  }

  /// Example for a music event
  static Future<void> logSongPlayed(String songTitle, String artist) async {
    await _analytics.logEvent(
      name: 'song_played',
      parameters: <String, Object>{'song_title': songTitle, 'artist': artist},
    );
  }
}
