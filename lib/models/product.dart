class Product {
  final int id;
  final int? yardId;
  final String name;
  final String? description;
  final String? category;
  final double price;
  final double? originalPrice;
  final double memberPrice;
  final int stock;
  final bool isAvailable;
  final bool isFeatured;
  final bool isFlashSale; // 限时抢购
  final List<String>? tags;
  final String? coverImage;
  final String? image;
  final List<String>? images; // 多图支持
  final String? yardName;

  Product({
    required this.id,
    this.yardId,
    required this.name,
    this.description,
    this.category,
    required this.price,
    this.originalPrice,
    required this.memberPrice,
    this.stock = 0,
    this.isAvailable = true,
    this.isFeatured = false,
    this.isFlashSale = false,
    this.tags,
    this.coverImage,
    this.image,
    this.images,
    this.yardName,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      yardId: json['yard_id'],
      name: json['name'] ?? '',
      description: json['description'],
      category: json['category'],
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0,
      originalPrice: double.tryParse(json['original_price']?.toString() ?? '0'),
      memberPrice: double.tryParse(json['member_price']?.toString() ?? '0') ?? 0,
      stock: json['stock'] ?? 0,
      isAvailable: json['is_available'] == 1 || json['is_available'] == true,
      isFeatured: json['is_featured'] == 1 || json['is_featured'] == true,
      isFlashSale: json['is_flash_sale'] == 1 || json['is_flash_sale'] == true,
      tags: json['tags'] != null ? List<String>.from(json['tags']) : null,
      coverImage: json['cover_image'],
      image: json['image'] ?? json['cover_image'],
      images: json['images'] != null 
          ? List<String>.from(json['images'] is String 
              ? json['images'].toString().split(',') 
              : json['images'])
          : null,
      yardName: json['yard_name'],
    );
  }
}

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });
}
