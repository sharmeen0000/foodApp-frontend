import 'menu_item.dart';

class Restaurant {
  final String id;
  final String name;
  final String cuisine;
  final double rating;
  final int reviewsCount;
  final String deliveryTime;
  final double distanceKm;
  final double costForTwo;
  final String offer;
  final bool isPromoted;
  final bool isPureVeg;
  final String imageUrl;
  final String address;
  final List<MenuItem> menu;

  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.rating,
    required this.reviewsCount,
    required this.deliveryTime,
    required this.distanceKm,
    required this.costForTwo,
    required this.offer,
    this.isPromoted = false,
    this.isPureVeg = false,
    required this.imageUrl,
    required this.address,
    this.menu = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'cuisine': cuisine,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'deliveryTime': deliveryTime,
      'distanceKm': distanceKm,
      'costForTwo': costForTwo,
      'offer': offer,
      'isPromoted': isPromoted,
      'isPureVeg': isPureVeg,
      'imageUrl': imageUrl,
      'address': address,
    };
  }

  factory Restaurant.fromMap(Map<String, dynamic> map, {List<MenuItem> menu = const []}) {
    return Restaurant(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      cuisine: map['cuisine'] ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 4.0,
      reviewsCount: (map['reviewsCount'] as num?)?.toInt() ?? 0,
      deliveryTime: map['deliveryTime'] ?? '30 mins',
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 2.0,
      costForTwo: (map['costForTwo'] as num?)?.toDouble() ?? 300.0,
      offer: map['offer'] ?? '',
      isPromoted: map['isPromoted'] ?? false,
      isPureVeg: map['isPureVeg'] ?? false,
      imageUrl: map['imageUrl'] ?? '',
      address: map['address'] ?? '',
      menu: menu,
    );
  }
}
