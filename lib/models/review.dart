class Review {
  final int id;
  final int userId;
  final int yardId;
  final int? bookingId;
  final double rating;
  final double? ratingClean;
  final double? ratingService;
  final double? ratingLocation;
  final double? ratingValue;
  final String content;
  final List<String> images;
  final String? reply;
  final DateTime? replyAt;
  final DateTime createdAt;
  final String? userName;
  final String? userAvatar;
  final String? yardName;

  Review({
    required this.id,
    required this.userId,
    required this.yardId,
    this.bookingId,
    required this.rating,
    this.ratingClean,
    this.ratingService,
    this.ratingLocation,
    this.ratingValue,
    required this.content,
    this.images = const [],
    this.reply,
    this.replyAt,
    DateTime? createdAt,
    this.userName,
    this.userAvatar,
    this.yardName,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Review.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      try {
        return DateTime.tryParse(value.toString());
      } catch (e) {
        return null;
      }
    }

    List<String> parseImages(dynamic value) {
      if (value == null) return [];
      if (value is String) {
        return value.split(',').where((s) => s.isNotEmpty).toList();
      }
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }
      return [];
    }

    return Review(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      yardId: json['yard_id'] ?? 0,
      bookingId: json['booking_id'],
      rating: double.tryParse(json['rating']?.toString() ?? '5') ?? 5.0,
      ratingClean: json['rating_clean'] != null 
          ? double.tryParse(json['rating_clean'].toString()) 
          : null,
      ratingService: json['rating_service'] != null 
          ? double.tryParse(json['rating_service'].toString()) 
          : null,
      ratingLocation: json['rating_location'] != null 
          ? double.tryParse(json['rating_location'].toString()) 
          : null,
      ratingValue: json['rating_value'] != null 
          ? double.tryParse(json['rating_value'].toString()) 
          : null,
      content: json['content'] ?? '',
      images: parseImages(json['images']),
      reply: json['reply'],
      replyAt: parseDate(json['reply_at']),
      createdAt: parseDate(json['created_at']) ?? DateTime.now(),
      userName: json['user_name'] ?? json['userName'],
      userAvatar: json['user_avatar'] ?? json['userAvatar'],
      yardName: json['yard_name'] ?? json['yardName'],
    );
  }

  String get timeAgo {
    final now = DateTime.now();
    final diff = now.difference(createdAt);
    
    if (diff.inDays > 365) {
      return '${(diff.inDays / 365).floor()}年前';
    } else if (diff.inDays > 30) {
      return '${(diff.inDays / 30).floor()}个月前';
    } else if (diff.inDays > 0) {
      return '${diff.inDays}天前';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}小时前';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}分钟前';
    }
    return '刚刚';
  }
}
