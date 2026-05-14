import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import '../models/product_model.dart';

class ApiService {
  static const String _baseUrl = 'https://task.itprojects.web.id';
  static const String _tokenKey = 'auth_token';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  Future<void> deleteToken() => _storage.delete(key: _tokenKey);

  Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> login(String nim) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/auth/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'username': nim, 'password': nim}),
      );

      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final data = body['data'] as Map<String, dynamic>?;
        if (data != null && data['token'] != null) {
          await saveToken(data['token'] as String);
          final user = User.fromJson(data['user'] as Map<String, dynamic>);
          return {'success': true, 'user': user, 'message': 'Login berhasil'};
        }
      }

      final message = body['message'] as String? ??
          body['error'] as String? ??
          'Login gagal. Periksa kembali username dan password.';
      return {'success': false, 'user': null, 'message': message};
    } catch (e) {
      return {
        'success': false,
        'user': null,
        'message': 'Tidak ada koneksi internet. Periksa jaringan Anda.'
      };
    }
  }

  Future<List<Product>> getProducts() async {
    try {
      final headers = await _authHeaders();
      final response = await http.get(
        Uri.parse('$_baseUrl/api/products'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        List<dynamic> list;
        if (body is Map<String, dynamic>) {
          list = (body['data'] as List<dynamic>?) ?? [];
        } else if (body is List<dynamic>) {
          list = body;
        } else {
          list = [];
        }
        return list
            .map((e) => Product.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> addProduct({
    required String name,
    required double price,
    required String description,
  }) async {
    try {
      final headers = await _authHeaders();
      final response = await http.post(
        Uri.parse('$_baseUrl/api/products'),
        headers: headers,
        body: jsonEncode({
          'name': name,
          'price': price.toInt(),
          'description': description,
        }),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'message': 'Produk berhasil ditambahkan'};
      }
      Map<String, dynamic> body = {};
      try {
        body = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (_) {}
      return {
        'success': false,
        'message': body['message'] as String? ??
            'Gagal menambahkan produk (HTTP ${response.statusCode})',
      };
    } catch (e) {
      return {'success': false, 'message': 'Tidak ada koneksi internet'};
    }
  }

  Future<bool> deleteProduct(int id) async {
    try {
      final headers = await _authHeaders();
      final response = await http.delete(
        Uri.parse('$_baseUrl/api/products/$id'),
        headers: headers,
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>> submitAssignment({
    required String name,
    required double price,
    required String description,
    required String githubUrl,
  }) async {
    try {
      final headers = await _authHeaders();
      final response = await http.post(
        Uri.parse('$_baseUrl/api/products/submit'),
        headers: headers,
        body: jsonEncode({
          'name': name,
          'price': price.toInt(),
          'description': description,
          'github_url': githubUrl,
        }),
      );

      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': body['message'] as String? ?? 'Tugas berhasil dikumpulkan!'
        };
      }

      return {
        'success': false,
        'message': body['message'] as String? ?? 'Gagal mengumpulkan tugas.'
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak ada koneksi internet. Periksa jaringan Anda.'
      };
    }
  }
}
