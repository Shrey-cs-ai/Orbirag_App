import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_constants.dart';

class AuthUser {
  final String id;
  final String username;
  final String? email;
  final String? avatarBase64;
  final String role;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLogin;

  AuthUser({
    required this.id,
    required this.username,
    this.email,
    this.avatarBase64,
    required this.role,
    required this.isActive,
    required this.createdAt,
    this.lastLogin,
  });

  bool get isAdmin => role == 'admin';

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id'].toString(),
        username: (json['display_name'] ?? json['username'] ?? '').toString(),
        email: json['email'],
        avatarBase64: json['avatar_base64'],
        role: json['role'] ?? 'user',
        isActive: json['is_active'] ?? true,
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
        lastLogin: json['last_login'] != null
            ? DateTime.tryParse(json['last_login'].toString())
            : null,
      );
}

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  String get _baseUrl => AppConstants.researchBaseUrl;
  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  String? _token;
  AuthUser? _currentUser;

  String? get token => _token;
  AuthUser? get currentUser => _currentUser;
  bool get isLoggedIn => _token != null && _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    final userJson = prefs.getString(_userKey);
    if (userJson != null) {
      _currentUser = AuthUser.fromJson(jsonDecode(userJson));
    }
  }

  Future<AuthUser> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['detail'] ?? 'Login failed');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    _token = data['access_token'];
    _currentUser = AuthUser.fromJson(data['user']);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, _token!);
    await prefs.setString(_userKey, jsonEncode(data['user']));

    return _currentUser!;
  }

  Future<void> logout() async {
    _token = null;
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  Map<String, String> get authHeaders => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<void> refreshMe() async {
    if (_token == null) return;
    final response = await http.get(
      Uri.parse('$_baseUrl/auth/me'),
      headers: authHeaders,
    );
    if (response.statusCode == 200) {
      _currentUser = AuthUser.fromJson(jsonDecode(response.body));
    }
  }

  Future<void> syncUserToBackend({
    required String uid,
    String? email,
    String? displayName,
    String? provider,
    String? photoUrl,
  }) async {
    try {
      final idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
      if (idToken == null || idToken.isEmpty) {
        debugPrint('[Auth] sync skipped: no Firebase ID token');
        return;
      }
      final uri = Uri.parse('${AppConstants.researchBaseUrl}/auth/sync');
      final r = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $idToken',
            },
            body: jsonEncode({
              'firebase_uid': uid,
              'email': email,
              'display_name': displayName,
              'provider': provider ?? 'unknown',
              'photo_url': photoUrl,
            }),
          )
          .timeout(const Duration(seconds: 15));
      debugPrint('[Auth] sync status: ${r.statusCode}');
    } catch (e) {
      // Non-fatal — user is still logged in even if sync fails
      debugPrint('[Auth] sync failed: $e');
    }
  }

  Future<void> recordAdminLogin({
    required String email,
    String status = 'success',
    String? photoUrl,
  }) async {
    try {
      final idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
      if (idToken == null || idToken.isEmpty) {
        debugPrint('[Auth] login record skipped: no Firebase ID token');
        return;
      }
      final uri = Uri.parse('http://localhost:8001/api/admin/logins/record');
      final r = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $idToken',
            },
            body: jsonEncode({
              'email': email,
              'status': status,
              'photo_url': photoUrl,
            }),
          )
          .timeout(const Duration(seconds: 5));
      if (r.statusCode == 401) {
        debugPrint('[Auth] login record returned 401 Unauthorized');
      }
    } catch (e) {
      // Non-fatal — user's login still succeeds without errors
      debugPrint('[Auth] Silent admin login record error: $e');
    }
  }

  Future<Map<String, dynamic>?> registerStudent({
    String? name,
    String? email,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final token = await user?.getIdToken();
      final effectiveEmail = email ?? user?.email ?? '';
      final uri =
          Uri.parse('${AppConstants.researchBaseUrl}/admin/students/register');
      final r = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'email': effectiveEmail,
              'name': name ?? user?.displayName,
              'external_uid': user?.uid,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (r.statusCode == 200) {
        return jsonDecode(r.body) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('[Auth] registerStudent failed: $e');
    }
    return null;
  }
}
