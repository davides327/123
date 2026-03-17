import 'api_service.dart';

/// 分销带货服务
class DistributionService {
  /// 生成分享链接
  static Future<Map<String, dynamic>> generateShareLink({
    required String type,
    required int targetId,
  }) async {
    try {
      final response = await ApiService.post('/distribution/share', body: {
        'type': type,
        'targetId': targetId,
      }, auth: true);
      
      if (response['success'] == true) {
        return {
          'success': true,
          'shareUrl': response['shareUrl'],
          'referCode': response['referCode'],
          'title': response['title'],
          'image': response['image'],
          'commissionRate': response['commissionRate'],
        };
      }
      
      return {
        'success': false,
        'message': response['error'] ?? '生成失败',
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
  
  /// 绑定分销关系
  static Future<Map<String, dynamic>> bindRelation(String referCode) async {
    try {
      final response = await ApiService.post('/distribution/bind', body: {
        'referCode': referCode,
      }, auth: true);
      
      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'],
          'referrerId': response['referrerId'],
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
  
  /// 获取分销中心数据
  static Future<Map<String, dynamic>?> getDistributionCenter() async {
    try {
      final response = await ApiService.get('/distribution/center', auth: true);
      
      if (response['success'] == true) {
        return {
          'referrer': response['data']['referrer'],
          'referrals': response['data']['referrals'],
          'stats': response['data']['stats'],
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  
  /// 获取分销订单列表
  static Future<List<Map<String, dynamic>>> getDistributionOrders({
    String? status,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      String endpoint = '/distribution/orders?page=$page&limit=$limit';
      if (status != null) {
        endpoint += '&status=$status';
      }
      
      final response = await ApiService.get(endpoint, auth: true);
      
      if (response['success'] == true) {
        return List<Map<String, dynamic>>.from(response['list']);
      }
      return [];
    } catch (e) {
      return [];
    }
  }
  
  /// 申请提现
  static Future<Map<String, dynamic>> withdraw({
    required double amount,
    String way = 'wechat',
  }) async {
    try {
      final response = await ApiService.post('/distribution/withdraw', body: {
        'amount': amount,
        'way': way,
      }, auth: true);
      
      if (response['success'] == true) {
        return {
          'success': true,
          'withdrawNo': response['withdrawNo'],
          'message': response['message'],
        };
      }
      
      return {
        'success': false,
        'message': response['error'] ?? '提现申请失败',
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
  
  /// 获取佣金记录
  static Future<List<Map<String, dynamic>>> getCommissionRecords({
    String? type,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      String endpoint = '/distribution/commissions?page=$page&limit=$limit';
      if (type != null) {
        endpoint += '&type=$type';
      }
      
      final response = await ApiService.get(endpoint, auth: true);
      
      if (response['success'] == true) {
        return List<Map<String, dynamic>>.from(response['list']);
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}
