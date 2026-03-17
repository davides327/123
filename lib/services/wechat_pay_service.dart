import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

/// 微信支付服务 - 通过后端API调用
class WechatPayService {
  // 实际部署时替换为真实配置
  static const String appId = 'wx_appid_placeholder';
  
  /// 统一下单获取支付参数（通过后端API）
  static Future<Map<String, dynamic>> createPayment({
    required int orderId,
    required double amount,
    String type = 'booking',
  }) async {
    try {
      final response = await ApiService.post('/pay/create', body: {
        'orderId': orderId,
        'amount': amount,
        'type': type,
      }, auth: true);
      
      if (response['success'] == true) {
        return {
          'success': true,
          'payParams': response['payParams'],
          'outTradeNo': response['outTradeNo'],
          'mode': response['mode'] ?? 'production',
        };
      }
      
      return {
        'success': false,
        'message': response['error'] ?? '支付创建失败',
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
  
  /// 创建推荐官购买订单并获取支付参数
  static Future<Map<String, dynamic>> purchaseMember({
    required int duration,
  }) async {
    try {
      // 1. 创建订单
      final purchaseRes = await ApiService.post('/member/purchase', body: {
        'duration': duration,
      }, auth: true);
      
      if (purchaseRes['success'] != true) {
        return {
          'success': false,
          'message': purchaseRes['error'] ?? '创建订单失败',
        };
      }
      
      // 2. 获取支付参数
      final payRes = await ApiService.post('/member/pay', body: {
        'purchaseId': purchaseRes['orderId'],
      }, auth: true);
      
      if (payRes['success'] == true) {
        return {
          'success': true,
          'orderNo': purchaseRes['orderNo'],
          'amount': purchaseRes['amount'],
          'payParams': payRes['payParams'],
          'outTradeNo': payRes['outTradeNo'],
          'mode': payRes['mode'] ?? 'production',
        };
      }
      
      return {
        'success': false,
        'message': payRes['error'] ?? '支付创建失败',
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
  
  /// 查询支付状态
  static Future<Map<String, dynamic>> queryPaymentStatus(String outTradeNo) async {
    try {
      final response = await ApiService.get('/pay/status/$outTradeNo', auth: true);
      
      return {
        'success': response['success'] == true,
        'status': response['status'],
        'tradeState': response['tradeState'],
        'payTime': response['payTime'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
  
  /// 获取会员价格
  static Future<List<Map<String, dynamic>>> getMemberPrices() async {
    try {
      final response = await ApiService.get('/member/price', auth: false);
      if (response['success'] == true) {
        return List<Map<String, dynamic>>.from(response['prices']);
      }
      return [];
    } catch (e) {
      return [];
    }
  }
  
  /// 获取当前会员状态
  static Future<Map<String, dynamic>> getMemberStatus() async {
    try {
      final response = await ApiService.get('/member/status', auth: true);
      return {
        'success': response['success'] == true,
        'isMember': response['isMember'] ?? false,
        'level': response['level'] ?? 0,
        'expiredAt': response['expiredAt'],
      };
    } catch (e) {
      return {
        'success': false,
        'isMember': false,
      };
    }
  }
  
  /// 获取推荐官订单列表
  static Future<List<Map<String, dynamic>>> getMemberOrders() async {
    try {
      final response = await ApiService.get('/member/orders', auth: true);
      if (response['success'] == true) {
        return List<Map<String, dynamic>>.from(response['list']);
      }
      return [];
    } catch (e) {
      return [];
    }
  }
  
  /// 申请退款
  static Future<Map<String, dynamic>> applyRefund({
    required int orderId,
    String? reason,
  }) async {
    try {
      final response = await ApiService.post('/refund/apply', body: {
        'orderId': orderId,
        'reason': reason,
      }, auth: true);
      
      return {
        'success': response['success'] == true,
        'outRefundNo': response['outRefundNo'],
        'message': response['message'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
  
  /// 查询退款状态
  static Future<Map<String, dynamic>> queryRefundStatus(String outRefundNo) async {
    try {
      final response = await ApiService.get('/refund/status/$outRefundNo', auth: true);
      
      return {
        'success': response['success'] == true,
        'refund': response['refund'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
}
