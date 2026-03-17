import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  bool get isMerchant => _user?.userType == 'yard_owner';

  Future<bool> login(String phone, {String? password}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.post('/auth/phone', 
        body: {'phone': phone, 'password': password}, 
        auth: false
      );
      
      if (response['success'] == true) {
        await ApiService.setToken(response['token']);
        _user = User.fromJson(response['user']);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        // 登录失败但未抛出异常
        _error = response['message'] ?? response['error'] ?? '登录失败';
      }
    } catch (e) {
      _error = e.toString();
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> loginWithCode(String phone, String code) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.post('/auth/phoneCode', 
        body: {'phone': phone, 'code': code}, 
        auth: false
      );
      
      if (response['success'] == true) {
        await ApiService.setToken(response['token']);
        _user = User.fromJson(response['user']);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['message'] ?? response['error'] ?? '验证码登录失败';
      }
    } catch (e) {
      _error = e.toString();
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    await ApiService.clearToken();
    _user = null;
    notifyListeners();
  }

  Future<bool> loadUserInfo() async {
    try {
      final response = await ApiService.get('/user/info');
      if (response['success'] == true) {
        _user = User.fromJson(response['user']);
        notifyListeners();
        return true;
      }
    } catch (e) {
      _error = e.toString();
    }
    return false;
  }

  /// 检查登录状态（用于启动页）
  Future<bool> checkLogin() async {
    final token = await ApiService.getToken();
    if (token == null) return false;
    return await loadUserInfo();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
