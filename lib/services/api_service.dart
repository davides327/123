import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// API 配置
class ApiConfig {
  // 生产环境配置
  static const String prodBaseUrl = 'https://api.banyin.com/api/v1';
  
  // 开发环境配置
  static const String devBaseUrl = 'http://43.156.176.64:3001/api/v1';
  
  // 根据环境选择（开发时使用devBaseUrl）
  static const String baseUrl = devBaseUrl;
  
  // 备用服务器
  static const List<String> backupUrls = [
    'http://43.156.176.64:3001/api/v1',
  ];
}

class ApiService {
  static String get baseUrl => ApiConfig.baseUrl;
  static String? _token;

  static Future<String?> getToken() async {
    if (_token != null) return _token;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    return _token;
  }

  static Future<void> setToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  static Map<String, String> getHeaders({bool auth = true}) {
    final headers = {'Content-Type': 'application/json'};
    if (auth && _token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  static Future<dynamic> get(String endpoint, {bool auth = true, Map<String, String>? queryParams}) async {
    try {
      if (auth) await getToken();
      
      // 构建URI，包含查询参数
      Uri uri;
      if (queryParams != null && queryParams.isNotEmpty) {
        uri = Uri.parse('$baseUrl$endpoint').replace(queryParameters: queryParams);
      } else {
        uri = Uri.parse('$baseUrl$endpoint');
      }
      
      final response = await http.get(
        uri,
        headers: getHeaders(auth: auth),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('网络错误: $e');
    }
  }

  static Future<dynamic> post(String endpoint, {Map<String, dynamic>? body, bool auth = true}) async {
    try {
      if (auth) await getToken();
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: getHeaders(auth: auth),
        body: body != null ? jsonEncode(body) : null,
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('网络错误: $e');
    }
  }

  static Future<dynamic> put(String endpoint, {Map<String, dynamic>? body, bool auth = true}) async {
    try {
      if (auth) await getToken();
      final response = await http.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: getHeaders(auth: auth),
        body: body != null ? jsonEncode(body) : null,
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('网络错误: $e');
    }
  }

  static Future<dynamic> delete(String endpoint, {bool auth = true}) async {
    try {
      if (auth) await getToken();
      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: getHeaders(auth: auth),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('网络错误: $e');
    }
  }

  static dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      throw Exception('登录已过期，请重新登录');
    } else {
      try {
        final error = jsonDecode(response.body);
        throw Exception(error['error'] ?? '请求失败');
      } catch (_) {
        throw Exception('请求失败: ${response.statusCode}');
      }
    }
  }
}
