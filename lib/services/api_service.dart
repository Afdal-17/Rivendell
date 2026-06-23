import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static String? _token;
  
  // Stream untuk mendengarkan event unauthorized (401)
  static final _unauthorizedController = StreamController<void>.broadcast();
  static Stream<void> get onUnauthorized => _unauthorizedController.stream;

  static Future<String?> getToken() async {
    if (_token != null) return _token;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    return _token;
  }

  static Future<void> setToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }

  static Future<Map<String, String>> _headers({bool withAuth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (withAuth) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  /// GET request
  static Future<Map<String, dynamic>> get(String url, {bool withAuth = true, Map<String, String>? queryParams}) async {
    try {
      final qp = Map<String, String>.from(queryParams ?? {});
      qp['_t'] = DateTime.now().millisecondsSinceEpoch.toString(); // Bypass cache
      final uri = Uri.parse(url).replace(queryParameters: qp);
      final headers = await _headers(withAuth: withAuth);
      headers['Cache-Control'] = 'no-cache, no-store, must-revalidate';
      final response = await http.get(uri, headers: headers)
          .timeout(const Duration(seconds: 15));
      return _handleResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  /// POST request
  static Future<Map<String, dynamic>> post(String url, {Map<String, dynamic>? body, bool withAuth = true}) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: await _headers(withAuth: withAuth),
        body: body != null ? jsonEncode(body) : null,
      ).timeout(const Duration(seconds: 15));
      return _handleResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  /// PUT request
  static Future<Map<String, dynamic>> put(String url, {Map<String, dynamic>? body}) async {
    try {
      final response = await http.put(
        Uri.parse(url),
        headers: await _headers(),
        body: body != null ? jsonEncode(body) : null,
      ).timeout(const Duration(seconds: 15));
      return _handleResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  /// DELETE request
  static Future<Map<String, dynamic>> delete(String url) async {
    try {
      final response = await http.delete(Uri.parse(url), headers: await _headers())
          .timeout(const Duration(seconds: 15));
      return _handleResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  /// Multipart POST (for file upload)
  static Future<Map<String, dynamic>> postMultipart(String url, {required Map<String, String> fields, String? filePath, String fileField = 'gambar'}) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(url));
      final token = await getToken();
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.headers['Accept'] = 'application/json';
      request.fields.addAll(fields);
      if (filePath != null) {
        request.files.add(await http.MultipartFile.fromPath(fileField, filePath));
      }
      final streamed = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamed);
      return _handleResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Upload gagal: $e'};
    }
  }

  static Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      
      // Global 401 Handling
      if (response.statusCode == 401 || response.statusCode == 403 && data['message'] == 'Unauthenticated.') {
        clearToken();
        _unauthorizedController.add(null);
        return {
          'success': false,
          'message': 'Sesi telah habis. Silakan login kembali.',
          'unauthorized': true,
        };
      }
      
      if (response.statusCode != 200 && response.statusCode != 201) {
        debugPrint('⚠️ API ${response.statusCode}: ${response.body.length > 200 ? response.body.substring(0, 200) : response.body}');
      }
      return data;
    } catch (e) {
      debugPrint('❌ API parse error (${response.statusCode}): ${response.body.length > 200 ? response.body.substring(0, 200) : response.body}');
      return {
        'success': false,
        'message': 'Server error (${response.statusCode})',
      };
    }
  }
}
