enum OrderStatus {
  placed('Order Placed', 'Your order has been sent to the restaurant'),
  confirmed('Restaurant Confirmed', 'Restaurant has accepted and is preparing your food'),
  cooking('Kitchen Preparing', 'Master chef is preparing your meal with care'),
  riderAssigned('Rider Assigned', 'Delivery partner is arriving at the restaurant'),
  outForDelivery('Out for Delivery', 'Delivery partner is on the way to your door'),
  delivered('Order Delivered', 'Enjoy your meal! Please rate your experience');

  final String title;
  final String description;

  const OrderStatus(this.title, this.description);
}

class OrderItemSummary {
  final String menuItemId;
  final String name;
  final double price;
  final int quantity;
  final bool isVeg;

  const OrderItemSummary({
    required this.menuItemId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.isVeg,
  });

  Map<String, dynamic> toMap() => {
    'menuItemId': menuItemId,
    'name': name,
    'price': price,
    'quantity': quantity,
    'isVeg': isVeg,
  };

  factory OrderItemSummary.fromMap(Map<String, dynamic> map) => OrderItemSummary(
    menuItemId: map['menuItemId'] ?? '',
    name: map['name'] ?? '',
    price: (map['price'] as num?)?.toDouble() ?? 0.0,
    quantity: (map['quantity'] as num?)?.toInt() ?? 1,
    isVeg: map['isVeg'] ?? true,
  );
}

class Order {
  final String id;
  final String restaurantId;
  final String restaurantName;
  final List<OrderItemSummary> items;
  final double itemTotal;
  final double deliveryFee;
  final double platformFee;
  final double taxes;
  final double tip;
  final double discount;
  final double grandTotal;
  OrderStatus status;
  final String deliveryAddress;
  final String riderName;
  final String riderPhone;
  final String riderVehicle;
  final String deliveryOtp;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.restaurantId,
    required this.restaurantName,
    required this.items,
    required this.itemTotal,
    required this.deliveryFee,
    required this.platformFee,
    required this.taxes,
    required this.tip,
    required this.discount,
    required this.grandTotal,
    this.status = OrderStatus.placed,
    required this.deliveryAddress,
    required this.riderName,
    required this.riderPhone,
    required this.riderVehicle,
    required this.deliveryOtp,
    required this.createdAt,
  });
}
