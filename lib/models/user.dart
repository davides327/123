class User {
  final int id;
  final String phone;
  final String? nickname;
  final String? avatar;
  final bool isMember;
  final int memberLevel;
  final int points;
  final String userType;
  final double balance;
  final bool isOwner;

  User({
    required this.id,
    required this.phone,
    this.nickname,
    this.avatar,
    this.isMember = false,
    this.memberLevel = 0,
    this.points = 0,
    this.userType = 'customer',
    this.balance = 0,
    this.isOwner = false,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      phone: json['phone'] ?? '',
      nickname: json['nickname'],
      avatar: json['avatar'],
      isMember: json['is_member'] == 1 || json['is_member'] == true,
      memberLevel: json['member_level'] ?? 0,
      points: json['points'] ?? 0,
      userType: json['user_type'] ?? 'customer',
      balance: double.tryParse(json['balance']?.toString() ?? '0') ?? 0,
      isOwner: json['is_owner'] == 1 || json['is_owner'] == true || json['user_type'] == 'owner',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'phone': phone,
    'nickname': nickname,
    'avatar': avatar,
    'is_member': isMember,
    'member_level': memberLevel,
    'points': points,
    'user_type': userType,
    'balance': balance,
  };
}

class MemberLevel {
  final int level;
  final String name;
  final double discount;

  MemberLevel({
    required this.level,
    required this.name,
    required this.discount,
  });

  factory MemberLevel.fromJson(Map<String, dynamic> json) {
    return MemberLevel(
      level: json['level'] ?? 0,
      name: json['name'] ?? '',
      discount: double.tryParse(json['discount']?.toString() ?? '1') ?? 1,
    );
  }
}
