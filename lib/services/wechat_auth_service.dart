import 'package:flutter/material.dart';
import 'api_service.dart';

/// 微信登录服务
class WechatAuthService {
  /// 微信登录（通过code）
  static Future<Map<String, dynamic>> loginWithWechat({
    required String code,
    Map<String, dynamic>? userInfo,
  }) async {
    try {
      final response = await ApiService.post('/auth/wechat', body: {
        'code': code,
        'userInfo': userInfo,
      }, auth: false);
      
      if (response['success'] == true) {
        // 保存token
        await ApiService.setToken(response['token']);
        
        return {
          'success': true,
          'token': response['token'],
          'isNew': response['isNew'] ?? false,
          'user': response['user'],
          'message': response['isNew'] == true ? '注册成功' : '登录成功',
        };
      }
      
      return {
        'success': false,
        'message': response['error'] ?? '登录失败',
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
  
  /// 绑定手机号
  static Future<Map<String, dynamic>> bindPhone({
    required String phone,
    String? code,
  }) async {
    try {
      final response = await ApiService.post('/auth/bindPhone', body: {
        'phone': phone,
        'code': code,
      }, auth: true);
      
      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'],
          'user': response['user'],
        };
      }
      
      return {
        'success': false,
        'message': response['error'] ?? '绑定失败',
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
  
  /// 获取手机号（通过微信解密）
  static Future<Map<String, dynamic>> getPhoneNumber({
    required String encryptedData,
    required String iv,
    required String code,
  }) async {
    try {
      final response = await ApiService.post('/auth/getPhoneNumber', body: {
        'encryptedData': encryptedData,
        'iv': iv,
        'code': code,
      }, auth: true);
      
      if (response['success'] == true) {
        return {
          'success': true,
          'phone': response['phone'],
          'message': response['message'],
        };
      }
      
      return {
        'success': false,
        'message': response['error'] ?? '获取手机号失败',
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
  
  /// 检查是否需要绑定手机号
  static Future<bool> needBindPhone() async {
    try {
      final userInfo = await ApiService.get('/user/info', auth: true);
      if (userInfo['success'] == true) {
        final user = userInfo['user'];
        return user['phone'] == null || user['phone'].toString().isEmpty;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
