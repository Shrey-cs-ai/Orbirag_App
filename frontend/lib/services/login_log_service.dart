import 'dart:convert';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/app_constants.dart';

/// Service to record student login activity with Firebase ID token.
class LoginLogService {
  static final LoginLogService instance = LoginLogService._internal();
  factory LoginLogService() => instance;
  LoginLogService._internal();

  /// Records login activity for the current Firebase authenticated user.
  /// Attaches the Firebase ID token in the Authorization header.
  static Future<void> recordLogin({
    String status = 'success',
    String? photoUrl,
    String? avatarBase64,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final email = user?.email;
      if (email == null || email.trim().isEmpty) return;

      final token = await user?.getIdToken();
      final uri =
          Uri.parse('${AppConstants.researchBaseUrl}/admin/logins/record');

      http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'email': email.trim().toLowerCase(),
              'status': status,
              'photo_url': photoUrl ?? user?.photoURL,
              'avatar_base64': avatarBase64,
            }),
          )
          .timeout(const Duration(seconds: 5))
          .catchError((e) {
        debugPrint('[LoginLogService] recordLogin error: $e');
        return http.Response('', 500);
      });
    } catch (e) {
      debugPrint('[LoginLogService] Silent error recording login: $e');
    }
  }
}

