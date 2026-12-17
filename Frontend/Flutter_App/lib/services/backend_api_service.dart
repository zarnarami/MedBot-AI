import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// REST API client connecting Flutter_App to the FastAPI Backend.
class BackendApiService {
  BackendApiService({String? baseUrl, FirebaseAuth? auth})
      : baseUrl = baseUrl ?? _defaultBaseUrl(),
        _auth = auth;

  final String baseUrl;
  final FirebaseAuth? _auth;
  String? _manualToken;

  static String _defaultBaseUrl() {
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  void setAuthToken(String? token) {
    _manualToken = token;
  }

  Future<String?> _resolveToken() async {
    if (_manualToken != null && _manualToken!.isNotEmpty) {
      return _manualToken;
    }
    try {
      final auth = _auth ?? FirebaseAuth.instance;
      return await auth.currentUser?.getIdToken();
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> getHealth() => _request('GET', '/health');

  Future<Map<String, dynamic>> getMyProfile() =>
      _request('GET', '/api/v1/users/me');

  Future<Map<String, dynamic>> updateMyProfile(Map<String, dynamic> payload) =>
      _request('PUT', '/api/v1/users/me', body: payload);

  Future<Map<String, dynamic>> getHealthProfile() =>
      _request('GET', '/api/v1/health-profile');

  Future<Map<String, dynamic>> upsertHealthProfile(
    Map<String, dynamic> payload,
  ) =>
      _request('PUT', '/api/v1/health-profile', body: payload);

  Future<Map<String, dynamic>> analyzeSymptoms(Map<String, dynamic> payload) =>
      _request('POST', '/api/v1/symptoms/analyze', body: payload);

  Future<Map<String, dynamic>> aiChat(
    String message, {
    String language = 'en',
  }) =>
      _request(
        'POST',
        '/api/v1/ai/chat',
        body: {'message': message, 'language': language},
      );

  Future<List<dynamic>> getHomeRemedies() async {
    final res = await _request('GET', '/api/v1/home-remedies');
    return (res['data'] as List<dynamic>?) ?? [];
  }

  Future<List<dynamic>> getMedicalSuggestions() async {
    final res = await _request('GET', '/api/v1/medical-suggestions');
    return (res['data'] as List<dynamic>?) ?? [];
  }

  Future<List<dynamic>> searchDoctors({
    String? specialization,
    String? location,
  }) async {
    final query = <String, String>{};
    if (specialization != null && specialization != 'All') {
      query['specialization'] = specialization;
    }
    if (location != null && location != 'All') {
      query['location'] = location;
    }
    final qs = query.isEmpty
        ? ''
        : '?${Uri(queryParameters: query).query}';
    final res = await _request('GET', '/api/v1/doctors$qs');
    return (res['data'] as List<dynamic>?) ?? [];
  }

  Future<Map<String, dynamic>> bookAppointment(Map<String, dynamic> payload) =>
      _request('POST', '/api/v1/appointments', body: payload);

  Future<List<dynamic>> listAppointments() async {
    final res = await _request('GET', '/api/v1/appointments');
    return (res['data'] as List<dynamic>?) ?? [];
  }

  Future<List<dynamic>> listMedicalRecords() async {
    final res = await _request('GET', '/api/v1/medical-records');
    return (res['data'] as List<dynamic>?) ?? [];
  }

  Future<List<dynamic>> listNotifications() async {
    final res = await _request('GET', '/api/v1/notifications');
    return (res['data'] as List<dynamic>?) ?? [];
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 8);
    try {
      final uri = Uri.parse('$baseUrl$path');
      final request = await client.openUrl(method, uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      final token = await _resolveToken();
      if (token != null && token.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      if (body != null) {
        request.write(jsonEncode(body));
      }
      final response = await request.close();
      final raw = await response.transform(utf8.decoder).join();
      final decoded = raw.isNotEmpty ? jsonDecode(raw) : <String, dynamic>{};
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded is Map<String, dynamic> ? decoded : {'data': decoded};
      }
      throw HttpException(
        'API ${response.statusCode}: ${decoded is Map ? decoded['detail'] ?? raw : raw}',
      );
    } finally {
      client.close();
    }
  }
}
