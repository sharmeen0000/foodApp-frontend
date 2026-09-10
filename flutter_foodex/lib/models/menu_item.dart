class MenuItem {
  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final double price;
  final double rating;
  final int ratingCount;
  final bool isVeg;
  final bool isBestseller;
  final String category;
  final String imageUrl;

  const MenuItem({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.price,
    required this.rating,
    required this.ratingCount,
    required this.isVeg,
    this.isBestseller = false,
    required this.category,
    required this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'restaurantId': restaurantId,
      'name': name,
      'description': description,
      'price': price,
      'rating': rating,
      'ratingCount': ratingCount,
      'isVeg': isVeg,
      'isBestseller': isBestseller,
      'category': category,
      'imageUrl': imageUrl,
    };
  }

  factory MenuItem.fromMap(Map<String, dynamic> map) {
    return MenuItem(
      id: map['id'] ?? '',
      restaurantId: map['restaurantId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.0,
      ratingCount: (map['ratingCount'] as num?)?.toInt() ?? 0,
      isVeg: map['isVeg'] ?? true,
      isBestseller: map['isBestseller'] ?? false,
      category: map['category'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
    );
  }
}
