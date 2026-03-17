import 'package:flutter/material.dart';
import '../models/coupon.dart';
import '../services/api_service.dart';

class CouponProvider with ChangeNotifier {
  List<UserCoupon> _userCoupons = [];
  List<Coupon> _availableCoupons = [];
  UserCoupon? _selectedCoupon;
  bool _isLoading = false;

  List<UserCoupon> get userCoupons => _userCoupons;
  List<Coupon> get availableCoupons => _availableCoupons;
  UserCoupon? get selectedCoupon => _selectedCoupon;
  bool get isLoading => _isLoading;

  List<UserCoupon> get usableCoupons => 
      _userCoupons.where((uc) => !uc.used && uc.coupon.isValid).toList();

  Future<void> fetchUserCoupons() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get('/user/coupons');
      if (response['success']) {
        _userCoupons = (response['data'] as List)
            .map((json) => UserCoupon.fromJson(json))
            .toList();
      }
    } catch (e) {
      debugPrint('获取优惠券失败: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAvailableCoupons({int? yardId}) async {
    _isLoading = true;
    notifyListeners();

    try {
      String url = '/coupons';
      if (yardId != null) {
        url += '?yard_id=$yardId';
      }
      
      final response = await ApiService.get(url);
      if (response['success']) {
        _availableCoupons = (response['data'] as List)
            .map((json) => Coupon.fromJson(json))
            .toList();
      }
    } catch (e) {
      debugPrint('获取可用优惠券失败: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> claimCoupon(int couponId) async {
    try {
      final response = await ApiService.post('/user/coupons', body: {
        'coupon_id': couponId,
      });
      
      if (response['success']) {
        await fetchUserCoupons();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('领取优惠券失败: $e');
      return false;
    }
  }

  void selectCoupon(UserCoupon? coupon) {
    _selectedCoupon = coupon;
    notifyListeners();
  }

  void clearSelectedCoupon() {
    _selectedCoupon = null;
    notifyListeners();
  }

  double calculateDiscount(double orderAmount) {
    if (_selectedCoupon == null) return 0;
    return _selectedCoupon!.coupon.calculateDiscount(orderAmount);
  }

  Future<bool> useCoupon(int userCouponId, int bookingId) async {
    try {
      final response = await ApiService.post('/user/coupons/$userCouponId/use', body: {
        'booking_id': bookingId,
      });
      
      if (response['success']) {
        await fetchUserCoupons();
        _selectedCoupon = null;
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('使用优惠券失败: $e');
      return false;
    }
  }
}
