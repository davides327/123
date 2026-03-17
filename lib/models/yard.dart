class Yard {
  final int id;
  final int? ownerId;
  final String name;
  final String? description;
  final String? location;
  final String? address;
  final double pricePerNight;
  final double memberPrice;
  final double originalPrice;
  final List<String>? facilities;
  final String? coverImage;
  final List<String>? images; // 多图支持
  final List<String>? tags;
  final String? area;
  final int capacity;
  final double rating;
  final int reviewCount;
  final bool isAvailable;
  final bool isFeatured;
  final double? latitude;
  final double? longitude;
  // 新增房东信息
  final String? ownerName;
  final String? ownerAvatar;
  final String? roomType; // 如"2室1厅"

  Yard({
    required this.id,
    this.ownerId,
    required this.name,
    this.description,
    this.location,
    this.address,
    required this.pricePerNight,
    required this.memberPrice,
    required this.originalPrice,
    this.facilities,
    this.coverImage,
    this.images,
    this.tags,
    this.area,
    this.capacity = 2,
    this.rating = 5.0,
    this.reviewCount = 0,
    this.isAvailable = true,
    this.isFeatured = false,
    this.latitude,
    this.longitude,
    this.ownerName,
    this.ownerAvatar,
    this.roomType,
  });

  factory Yard.fromJson(Map<String, dynamic> json) {
    return Yard(
      id: json['id'] ?? 0,
      ownerId: json['owner_id'],
      name: json['name'] ?? '',
      description: json['description'],
      location: json['location'],
      address: json['address'],
      pricePerNight: double.tryParse(json['price_per_night']?.toString() ?? '0') ?? 0,
      memberPrice: double.tryParse(json['member_price']?.toString() ?? '0') ?? 0,
      originalPrice: double.tryParse(json['original_price']?.toString() ?? '0') ?? 0,
      facilities: json['facilities'] != null 
          ? List<String>.from(json['facilities'] is String 
              ? json['facilities'].toString().split(',') 
              : json['facilities'])
          : null,
      coverImage: json['cover_image'],
      images: json['images'] != null 
          ? List<String>.from(json['images'] is String 
              ? json['images'].toString().split(',') 
              : json['images'])
          : null,
      tags: json['tags'] != null 
          ? List<String>.from(json['tags'] is String 
              ? json['tags'].toString().split(',') 
              : json['tags'])
          : null,
      area: json['area'],
      capacity: json['capacity'] ?? 2,
      rating: double.tryParse(json['rating']?.toString() ?? '5') ?? 5.0,
      reviewCount: json['review_count'] ?? 0,
      isAvailable: json['is_available'] == 1 || json['is_available'] == true,
      isFeatured: json['is_featured'] == 1 || json['is_featured'] == true,
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      longitude: double.tryParse(json['longitude']?.toString() ?? ''),
      ownerName: json['owner_name'],
      ownerAvatar: json['owner_avatar'],
      roomType: json['room_type'],
    );
  }
}

class RoomType {
  final int id;
  final int yardId;
  final String name;
  final String? description;
  final double price;
  final double memberPrice;
  final int capacity;
  final String? bedType;
  final String? area;
  final bool isAvailable;

  RoomType({
    required this.id,
    required this.yardId,
    required this.name,
    this.description,
    required this.price,
    required this.memberPrice,
    this.capacity = 2,
    this.bedType,
    this.area,
    this.isAvailable = true,
  });

  factory RoomType.fromJson(Map<String, dynamic> json) {
    return RoomType(
      id: json['id'] ?? 0,
      yardId: json['yard_id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0,
      memberPrice: double.tryParse(json['member_price']?.toString() ?? '0') ?? 0,
      capacity: json['capacity'] ?? 2,
      bedType: json['bed_type'],
      area: json['area'],
      isAvailable: json['is_available'] == 1 || json['is_available'] == true,
    );
  }
}

class Review {
  final int id;
  final int yardId;
  final int userId;
  final int rating;
  final String? content;
  final String? nickname;
  final List<String>? images;
  final String? reply;
  final String? createdAt;
  final bool isPublic;

  Review({
    required this.id,
    required this.yardId,
    required this.userId,
    required this.rating,
    this.content,
    this.nickname,
    this.images,
    this.reply,
    this.createdAt,
    this.isPublic = true,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] ?? 0,
      yardId: json['yard_id'] ?? 0,
      userId: json['user_id'] ?? 0,
      rating: json['rating'] ?? 5,
      content: json['content'],
      nickname: json['nickname'] ?? json['user_nickname'],
      images: json['images'] != null 
          ? List<String>.from(json['images'] is String 
              ? json['images'].toString().split(',') 
              : json['images'])
          : null,
      reply: json['reply'],
      createdAt: json['created_at'],
      isPublic: json['is_public'] == 1 || json['is_public'] == true,
    );
  }
}
