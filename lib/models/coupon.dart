class Coupon {
  final int id;
  final String name;
  final String code;
  final String type; // 'amount' 满减, 'percent' 折扣
  final double discountValue;
  final double minOrderAmount;
  final DateTime? validStart;
  final DateTime? validEnd;
  final int usageLimit;
  final int usedCount;
  final String status;
  final int? yardId;
  final String? yardName;

  Coupon({
    required this.id,
    required this.name,
    required this.code,
    required this.type,
    required this.discountValue,
    this.minOrderAmount = 0,
    this.validStart,
    this.validEnd,
    this.usageLimit = 0,
    this.usedCount = 0,
    this.status = 'active',
    this.yardId,
    this.yardName,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      try {
        return DateTime.tryParse(value.toString());
      } catch (e) {
        return null;
      }
    }

    return Coupon(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      type: json['type'] ?? 'amount',
      discountValue: double.tryParse(json['discount_value']?.toString() ?? '0') ?? 0,
      minOrderAmount: double.tryParse(json['min_order_amount']?.toString() ?? '0') ?? 0,
      validStart: parseDate(json['valid_start']),
      validEnd: parseDate(json['valid_end']),
      usageLimit: json['usage_limit'] ?? 0,
      usedCount: json['used_count'] ?? 0,
      status: json['status'] ?? 'active',
      yardId: json['yard_id'],
      yardName: json['yard_name'],
    );
  }

  bool get isValid {
    final now = DateTime.now();
    if (status != 'active') return false;
    if (validStart != null && now.isBefore(validStart!)) return false;
    if (validEnd != null && now.isAfter(validEnd!)) return false;
    if (usageLimit > 0 && usedCount >= usageLimit) return false;
    return true;
  }

  String get discountText {
    if (type == 'percent') {
      return '${discountValue.toInt()}折';
    }
    return '¥${discountValue.toInt()}';
  }

  String get conditionText {
    if (minOrderAmount > 0) {
      return '满¥${minOrderAmount.toInt()}可用';
    }
    return '无门槛';
  }

  double calculateDiscount(double orderAmount) {
    if (!isValid) return 0;
    if (orderAmount < minOrderAmount) return 0;
    
    if (type == 'percent') {
      return orderAmount * (1 - discountValue / 10);
    }
    return discountValue;
  }
}

class UserCoupon {
  final int id;
  final int userId;
  final int couponId;
  final Coupon coupon;
  final bool used;
  final DateTime? usedAt;
  final DateTime createdAt;

  UserCoupon({
    required this.id,
    required this.userId,
    required this.couponId,
    required this.coupon,
    this.used = false,
    this.usedAt,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory UserCoupon.fromJson(Map<String, dynamic> json) {
    return UserCoupon(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      couponId: json['coupon_id'] ?? 0,
      coupon: Coupon.fromJson(json['coupon'] ?? {}),
      used: json['used'] == true || json['used'] == 1,
      usedAt: json['used_at'] != null 
          ? DateTime.tryParse(json['used_at'].toString()) 
          : null,
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
