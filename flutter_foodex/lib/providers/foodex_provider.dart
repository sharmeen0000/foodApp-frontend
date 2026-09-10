import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/restaurant.dart';
import '../models/menu_item.dart';
import '../models/cart_item.dart';
import '../models/order.dart';

class UserProfile {
  String name;
  String email;
  String phone;
  String defaultAddress;

  UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.defaultAddress,
  });
}

class FoodExProvider extends ChangeNotifier {
  List<Restaurant> _restaurants = [];
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _filterVegOnly = false;
  bool _filterHighRating = false;
  bool _filterFastDelivery = false;
  bool _filterOffers = false;

  final List<CartItem> _cartItems = [];
  final List<Order> _orders = [];
  Order? _activeOrder;

  UserProfile _userProfile = UserProfile(
    name: 'Sharmeen Salahuddin',
    email: 'sharmeensalahuddin2006@gmail.com',
    phone: '+91 98765 43210',
    defaultAddress: 'Flat 402, Royal Palms Heights, Indiranagar, Bengaluru - 560038',
  );

  bool _isSignedIn = true;

  FoodExProvider() {
    _loadSampleRestaurants();
  }

  // Getters
  List<Restaurant> get restaurants => _restaurants;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get filterVegOnly => _filterVegOnly;
  bool get filterHighRating => _filterHighRating;
  bool get filterFastDelivery => _filterFastDelivery;
  bool get filterOffers => _filterOffers;
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  List<Order> get orders => List.unmodifiable(_orders);
  Order? get activeOrder => _activeOrder;
  UserProfile get userProfile => _userProfile;
  bool get isSignedIn => _isSignedIn;

  int get cartCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get cartItemTotal => _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  List<Restaurant> get filteredRestaurants {
    return _restaurants.where((r) {
      if (_filterVegOnly && !r.isPureVeg) return false;
      if (_filterHighRating && r.rating < 4.5) return false;
      if (_filterFastDelivery && !r.deliveryTime.contains('15') && !r.deliveryTime.contains('20') && !r.deliveryTime.contains('25')) return false;
      if (_filterOffers && (r.offer.isEmpty || r.offer == 'None')) return false;

      if (_selectedCategory != 'All') {
        final matchesCuisine = r.cuisine.toLowerCase().contains(_selectedCategory.toLowerCase());
        final matchesMenu = r.menu.any((m) => m.category.toLowerCase().contains(_selectedCategory.toLowerCase()));
        if (!matchesCuisine && !matchesMenu) return false;
      }

      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesName = r.name.toLowerCase().contains(q);
        final matchesCuisine = r.cuisine.toLowerCase().contains(q);
        final matchesMenu = r.menu.any((m) => m.name.toLowerCase().contains(q));
        if (!matchesName && !matchesCuisine && !matchesMenu) return false;
      }

      return true;
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectCategory(String cat) {
    _selectedCategory = (_selectedCategory == cat) ? 'All' : cat;
    notifyListeners();
  }

  void toggleVegOnly() {
    _filterVegOnly = !_filterVegOnly;
    notifyListeners();
  }

  void toggleHighRating() {
    _filterHighRating = !_filterHighRating;
    notifyListeners();
  }

  void toggleFastDelivery() {
    _filterFastDelivery = !_filterFastDelivery;
    notifyListeners();
  }

  void toggleOffers() {
    _filterOffers = !_filterOffers;
    notifyListeners();
  }

  // Cart operations
  void addToCart(MenuItem item, String restaurantId, String restaurantName) {
    // If cart has items from different restaurant, clear first (Zomato behavior)
    if (_cartItems.isNotEmpty && _cartItems.first.restaurantId != restaurantId) {
      _cartItems.clear();
    }

    final index = _cartItems.indexWhere((c) => c.menuItem.id == item.id);
    if (index != -1) {
      _cartItems[index].quantity++;
    } else {
      _cartItems.add(CartItem(
        menuItem: item,
        restaurantId: restaurantId,
        restaurantName: restaurantName,
      ));
    }
    notifyListeners();
  }

  void removeFromCart(String menuItemId) {
    final index = _cartItems.indexWhere((c) => c.menuItem.id == menuItemId);
    if (index != -1) {
      if (_cartItems[index].quantity > 1) {
        _cartItems[index].quantity--;
      } else {
        _cartItems.removeAt(index);
      }
      notifyListeners();
    }
  }

  int getItemQuantity(String menuItemId) {
    final item = _cartItems.firstWhere(
      (c) => c.menuItem.id == menuItemId,
      orElse: () => CartItem(
        menuItem: const MenuItem(id: '', restaurantId: '', name: '', description: '', price: 0, rating: 0, ratingCount: 0, isVeg: true, category: '', imageUrl: ''),
        restaurantId: '',
        restaurantName: '',
        quantity: 0,
      ),
    );
    return item.quantity;
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  void updateDeliveryAddress(String newAddress) {
    _userProfile.defaultAddress = newAddress;
    notifyListeners();
  }

  void updateProfile(String name, String email) {
    _userProfile.name = name;
    _userProfile.email = email;
    _isSignedIn = true;
    notifyListeners();
  }

  // Place order & start real-time tracking simulation
  Order? placeOrder({double tip = 20.0, String? customAddress}) {
    if (_cartItems.isEmpty) return null;

    final subtotal = cartItemTotal;
    final deliveryFee = subtotal > 500 ? 0.0 : 35.0;
    const platformFee = 7.0;
    final taxes = subtotal * 0.05;
    final discount = subtotal >= 400 ? 50.0 : 0.0;
    final grandTotal = subtotal + deliveryFee + platformFee + taxes + tip - discount;

    final orderId = 'FDX${100000 + Random().nextInt(900000)}';
    final otp = '${1000 + Random().nextInt(9000)}';

    final order = Order(
      id: orderId,
      restaurantId: _cartItems.first.restaurantId,
      restaurantName: _cartItems.first.restaurantName,
      items: _cartItems.map((c) => OrderItemSummary(
        menuItemId: c.menuItem.id,
        name: c.menuItem.name,
        price: c.menuItem.price,
        quantity: c.quantity,
        isVeg: c.menuItem.isVeg,
      )).toList(),
      itemTotal: subtotal,
      deliveryFee: deliveryFee,
      platformFee: platformFee,
      taxes: taxes,
      tip: tip,
      discount: discount,
      grandTotal: grandTotal,
      deliveryAddress: customAddress ?? _userProfile.defaultAddress,
      riderName: 'Ramesh Kumar',
      riderPhone: '+91 98450 12345',
      riderVehicle: 'Honda Activa (KA-03-EM-4921)',
      deliveryOtp: otp,
      createdAt: DateTime.now(),
    );

    _orders.insert(0, order);
    _activeOrder = order;
    _cartItems.clear();
    notifyListeners();

    _simulateOrderProgress(order);
    return order;
  }

  void _simulateOrderProgress(Order order) {
    final stages = [
      OrderStatus.confirmed,
      OrderStatus.cooking,
      OrderStatus.riderAssigned,
      OrderStatus.outForDelivery,
      OrderStatus.delivered,
    ];

    int currentStage = 0;
    Timer.periodic(const Duration(seconds: 12), (timer) {
      if (currentStage < stages.length) {
        order.status = stages[currentStage];
        currentStage++;
        notifyListeners();
      } else {
        timer.cancel();
      }
    });
  }

  void _loadSampleRestaurants() {
    _restaurants = [
      Restaurant(
        id: 'r1',
        name: 'Meghana Foods',
        cuisine: 'Biryani, Andhra, North Indian',
        rating: 4.6,
        reviewsCount: 14200,
        deliveryTime: '25-30 mins',
        distanceKm: 2.4,
        costForTwo: 500.0,
        offer: '50% OFF up to ₹100',
        isPromoted: true,
        isPureVeg: false,
        imageUrl: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=800&auto=format&fit=crop',
        address: '100ft Road, Indiranagar, Bengaluru',
        menu: [
          const MenuItem(
            id: 'm1_1',
            restaurantId: 'r1',
            name: 'Meghana Special Chicken Biryani',
            description: 'Flavorful basmati rice layered with spicy, tender boneless chicken tossed in Andhra spices.',
            price: 340.0,
            rating: 4.8,
            ratingCount: 3200,
            isVeg: false,
            isBestseller: true,
            category: 'Biryani',
            imageUrl: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm1_2',
            restaurantId: 'r1',
            name: 'Paneer Biryani',
            description: 'Fragrant aromatic rice cooked with soft cottage cheese marinated in Andhra spices.',
            price: 280.0,
            rating: 4.5,
            ratingCount: 1100,
            isVeg: true,
            isBestseller: true,
            category: 'Biryani',
            imageUrl: 'https://images.unsplash.com/photo-1645177628172-a94c1f96e6db?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm1_3',
            restaurantId: 'r1',
            name: 'Chicken 65',
            description: 'Crispy deep-fried chicken cubes tempered with curry leaves, yogurt, and fiery chillies.',
            price: 310.0,
            rating: 4.7,
            ratingCount: 2400,
            isVeg: false,
            isBestseller: false,
            category: 'Starters',
            imageUrl: 'https://images.unsplash.com/photo-1610057099431-d73a1c9d2f2f?w=500&auto=format&fit=crop',
          ),
        ],
      ),
      Restaurant(
        id: 'r2',
        name: 'Truffles Burger & Cafe',
        cuisine: 'Burgers, American, Continental, Shakes',
        rating: 4.7,
        reviewsCount: 28400,
        deliveryTime: '20-25 mins',
        distanceKm: 1.8,
        costForTwo: 450.0,
        offer: 'Flat ₹50 OFF',
        isPromoted: true,
        isPureVeg: false,
        imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800&auto=format&fit=crop',
        address: 'St. Marks Road, Bengaluru',
        menu: [
          const MenuItem(
            id: 'm2_1',
            restaurantId: 'r2',
            name: 'All American Cheese Burger',
            description: 'Charbroiled juicy patty topped with melted cheddar cheese, caramelized onions and mayo.',
            price: 260.0,
            rating: 4.9,
            ratingCount: 5400,
            isVeg: false,
            isBestseller: true,
            category: 'Burgers',
            imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm2_2',
            restaurantId: 'r2',
            name: 'Crunchy Veggie Delight Burger',
            description: 'Crisp vegetable patty with thousand island dressing, lettuce, and pickles.',
            price: 190.0,
            rating: 4.4,
            ratingCount: 1800,
            isVeg: true,
            isBestseller: false,
            category: 'Burgers',
            imageUrl: 'https://images.unsplash.com/photo-1550547660-d9450f859349?w=500&auto=format&fit=crop',
          ),
        ],
      ),
      Restaurant(
        id: 'r3',
        name: 'Udupi Krishna Grand',
        cuisine: 'South Indian, Dosa, Idli, Filter Coffee',
        rating: 4.8,
        reviewsCount: 19000,
        deliveryTime: '15-20 mins',
        distanceKm: 1.2,
        costForTwo: 200.0,
        offer: '20% OFF up to ₹50',
        isPromoted: false,
        isPureVeg: true,
        imageUrl: 'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?w=800&auto=format&fit=crop',
        address: 'CMH Road, Indiranagar, Bengaluru',
        menu: [
          const MenuItem(
            id: 'm3_1',
            restaurantId: 'r3',
            name: 'Ghee Masala Dosa',
            description: 'Crispy golden crepe roasted in pure desi ghee, filled with spiced mashed potato.',
            price: 95.0,
            rating: 4.9,
            ratingCount: 6500,
            isVeg: true,
            isBestseller: true,
            category: 'Dosa',
            imageUrl: 'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?w=500&auto=format&fit=crop',
          ),
        ],
      ),
      Restaurant(
        id: 'r4',
        name: 'Oven Story Pizza',
        cuisine: 'Pizza, Italian, Garlic Bread',
        rating: 4.4,
        reviewsCount: 8900,
        deliveryTime: '30-35 mins',
        distanceKm: 3.1,
        costForTwo: 600.0,
        offer: 'Buy 1 Get 1 Free',
        isPromoted: false,
        isPureVeg: false,
        imageUrl: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800&auto=format&fit=crop',
        address: 'Koramangala 5th Block, Bengaluru',
        menu: [
          const MenuItem(
            id: 'm4_1',
            restaurantId: 'r4',
            name: 'Middle Eastern Supreme Pizza',
            description: 'Cheese burst base with peri peri chicken, black olives, jalapenos, and mozzarella.',
            price: 450.0,
            rating: 4.5,
            ratingCount: 1900,
            isVeg: false,
            isBestseller: true,
            category: 'Pizza',
            imageUrl: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=500&auto=format&fit=crop',
          ),
        ],
      ),
    ];
    notifyListeners();
  }
}
