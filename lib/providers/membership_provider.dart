import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class MembershipProvider extends ChangeNotifier {
  bool _isMember = false;
  Map<String, dynamic>? _membership;
  bool _isLoading = false;

  bool get isMember => _isMember;
  Map<String, dynamic>? get membership => _membership;
  bool get isLoading => _isLoading;

  double get discountRate => _membership?['discount_rate'] ?? 1.0;

  Future<void> loadMembership() async {
    _isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService.get('/user/membership');
      _isMember = res['is_member'] ?? false;
      _membership = res['membership'];
    } catch (e) {
      _isMember = false;
      _membership = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  double getMemberPrice(double originalPrice) {
    if (!_isMember) return originalPrice;
    return originalPrice * discountRate;
  }

  Future<Map<String, dynamic>?> getProductMemberPrice(int productId) async {
    try {
      final res = await ApiService.get('/products/$productId/member-price');
      return res;
    } catch (e) {
      return null;
    }
  }
}
