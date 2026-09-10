import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/restaurant.dart';
import '../models/menu_item.dart';
import '../models/cart_item.dart';
import '../models/order.dart';

enum SortOption {
  popularity,
  ratingHighToLow,
  deliveryTimeFastest,
  costLowToHigh,
  costHighToLow,
}

enum RatingFilter {
  any,
  stars35,
  stars40,
  stars45,
}

enum PriceFilter {
  any,
  budget,   // < ₹250
  moderate, // ₹250 - ₹500
  premium,  // > ₹500
}

enum DeliveryTimeFilter {
  any,
  under25, // <= 25 mins
  under35, // <= 35 mins
}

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

  // Filters
  SortOption _sortOption = SortOption.popularity;
  RatingFilter _ratingFilter = RatingFilter.any;
  PriceFilter _priceFilter = PriceFilter.any;
  DeliveryTimeFilter _deliveryTimeFilter = DeliveryTimeFilter.any;
  bool _filterVegOnly = false;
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
  SortOption get sortOption => _sortOption;
  RatingFilter get ratingFilter => _ratingFilter;
  PriceFilter get priceFilter => _priceFilter;
  DeliveryTimeFilter get deliveryTimeFilter => _deliveryTimeFilter;
  bool get filterVegOnly => _filterVegOnly;
  bool get filterOffers => _filterOffers;
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  List<Order> get orders => List.unmodifiable(_orders);
  Order? get activeOrder => _activeOrder;
  UserProfile get userProfile => _userProfile;
  bool get isSignedIn => _isSignedIn;

  int get cartCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);
  double get cartItemTotal => _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  String? get currentCartRestaurantId => _cartItems.isEmpty ? null : _cartItems.first.restaurantId;
  String? get currentCartRestaurantName => _cartItems.isEmpty ? null : _cartItems.first.restaurantName;

  bool isDifferentRestaurant(String restaurantId) {
    return _cartItems.isNotEmpty && _cartItems.first.restaurantId != restaurantId;
  }

  int get activeFiltersCount {
    int count = 0;
    if (_sortOption != SortOption.popularity) count++;
    if (_ratingFilter != RatingFilter.any) count++;
    if (_priceFilter != PriceFilter.any) count++;
    if (_deliveryTimeFilter != DeliveryTimeFilter.any) count++;
    if (_filterVegOnly) count++;
    if (_filterOffers) count++;
    return count;
  }

  List<Restaurant> get filteredRestaurants {
    List<Restaurant> results = _restaurants.where((r) {
      // Veg Filter
      if (_filterVegOnly && !r.isPureVeg) return false;

      // Offers Filter
      if (_filterOffers && (r.offer.isEmpty || r.offer == 'None')) return false;

      // Rating Filter
      if (_ratingFilter == RatingFilter.stars45 && r.rating < 4.5) return false;
      if (_ratingFilter == RatingFilter.stars40 && r.rating < 4.0) return false;
      if (_ratingFilter == RatingFilter.stars35 && r.rating < 3.5) return false;

      // Price Filter (cost for two)
      if (_priceFilter == PriceFilter.budget && r.costForTwo > 250) return false;
      if (_priceFilter == PriceFilter.moderate && (r.costForTwo < 250 || r.costForTwo > 500)) return false;
      if (_priceFilter == PriceFilter.premium && r.costForTwo < 500) return false;

      // Delivery Time Filter
      final deliveryMinutes = _extractMaxDeliveryMinutes(r.deliveryTime);
      if (_deliveryTimeFilter == DeliveryTimeFilter.under25 && deliveryMinutes > 25) return false;
      if (_deliveryTimeFilter == DeliveryTimeFilter.under35 && deliveryMinutes > 35) return false;

      // Category / Cuisine Carousel Filter
      if (_selectedCategory != 'All') {
        final cat = _selectedCategory.toLowerCase();
        final matchesCuisine = r.cuisine.toLowerCase().contains(cat);
        final matchesMenu = r.menu.any((m) => m.category.toLowerCase().contains(cat));
        if (!matchesCuisine && !matchesMenu) return false;
      }

      // Search Query Filter: Matches restaurant name, cuisine, address, or dish items!
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final matchesName = r.name.toLowerCase().contains(q);
        final matchesCuisine = r.cuisine.toLowerCase().contains(q);
        final matchesAddress = r.address.toLowerCase().contains(q);
        final matchesDish = r.menu.any((m) =>
            m.name.toLowerCase().contains(q) ||
            m.description.toLowerCase().contains(q) ||
            m.category.toLowerCase().contains(q));

        if (!matchesName && !matchesCuisine && !matchesAddress && !matchesDish) return false;
      }

      return true;
    }).toList();

    // Apply Sorting
    switch (_sortOption) {
      case SortOption.ratingHighToLow:
        results.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortOption.deliveryTimeFastest:
        results.sort((a, b) {
          final timeA = _extractMaxDeliveryMinutes(a.deliveryTime);
          final timeB = _extractMaxDeliveryMinutes(b.deliveryTime);
          return timeA.compareTo(timeB);
        });
        break;
      case SortOption.costLowToHigh:
        results.sort((a, b) => a.costForTwo.compareTo(b.costForTwo));
        break;
      case SortOption.costHighToLow:
        results.sort((a, b) => b.costForTwo.compareTo(a.costForTwo));
        break;
      case SortOption.popularity:
      default:
        // By promoted first, then reviews count
        results.sort((a, b) {
          if (a.isPromoted && !b.isPromoted) return -1;
          if (!a.isPromoted && b.isPromoted) return 1;
          return b.reviewsCount.compareTo(a.reviewsCount);
        });
        break;
    }

    return results;
  }

  int _extractMaxDeliveryMinutes(String deliveryStr) {
    // Examples: "25-30 mins", "15-20 mins"
    final regex = RegExp(r'(\d+)');
    final matches = regex.allMatches(deliveryStr).map((m) => int.tryParse(m.group(0) ?? '') ?? 30).toList();
    if (matches.isEmpty) return 30;
    return matches.last;
  }

  // Filter & Search Modifiers
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectCategory(String cat) {
    _selectedCategory = (_selectedCategory == cat) ? 'All' : cat;
    notifyListeners();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void setRatingFilter(RatingFilter filter) {
    _ratingFilter = filter;
    notifyListeners();
  }

  void setPriceFilter(PriceFilter filter) {
    _priceFilter = filter;
    notifyListeners();
  }

  void setDeliveryTimeFilter(DeliveryTimeFilter filter) {
    _deliveryTimeFilter = filter;
    notifyListeners();
  }

  void toggleVegOnly() {
    _filterVegOnly = !_filterVegOnly;
    notifyListeners();
  }

  void toggleOffers() {
    _filterOffers = !_filterOffers;
    notifyListeners();
  }

  void clearAllFilters() {
    _sortOption = SortOption.popularity;
    _ratingFilter = RatingFilter.any;
    _priceFilter = PriceFilter.any;
    _deliveryTimeFilter = DeliveryTimeFilter.any;
    _filterVegOnly = false;
    _filterOffers = false;
    _selectedCategory = 'All';
    _searchQuery = '';
    notifyListeners();
  }

  // Cart operations
  void addToCart(MenuItem item, String restaurantId, String restaurantName, {bool forceClear = false}) {
    if (_cartItems.isNotEmpty && _cartItems.first.restaurantId != restaurantId) {
      if (forceClear) {
        _cartItems.clear();
      } else {
        // Handled by UI dialog
        return;
      }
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
        menuItem: const MenuItem(
          id: '',
          restaurantId: '',
          name: '',
          description: '',
          price: 0,
          rating: 0,
          ratingCount: 0,
          isVeg: true,
          category: '',
          imageUrl: '',
        ),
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
            description: 'Flavorful long-grain basmati rice layered with spicy, tender boneless chicken tossed in authentic Andhra masala.',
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
            description: 'Fragrant aromatic rice cooked with fresh cottage cheese cubes marinated in rich Andhra spice blend.',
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
            description: 'Crispy fried boneless chicken tossed with curry leaves, yogurt, and fiery green chillies.',
            price: 310.0,
            rating: 4.7,
            ratingCount: 2400,
            isVeg: false,
            isBestseller: false,
            category: 'Starters',
            imageUrl: 'https://images.unsplash.com/photo-1610057099431-d73a1c9d2f2f?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm1_4',
            restaurantId: 'r1',
            name: 'Andhra Chilli Chicken',
            description: 'Tender chicken pieces sautéed with crushed green chillies and traditional Telugu spices.',
            price: 320.0,
            rating: 4.6,
            ratingCount: 1850,
            isVeg: false,
            isBestseller: false,
            category: 'Starters',
            imageUrl: 'https://images.unsplash.com/photo-1626777552726-4a6b54c97e46?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm1_5',
            restaurantId: 'r1',
            name: 'Gulab Jamun (2 Pcs)',
            description: 'Soft melt-in-mouth milk dumplings soaked in cardamom infused warm sugar syrup.',
            price: 80.0,
            rating: 4.8,
            ratingCount: 920,
            isVeg: true,
            isBestseller: false,
            category: 'Desserts',
            imageUrl: 'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?w=500&auto=format&fit=crop',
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
            description: 'Charbroiled juicy patty topped with melted aged cheddar, caramelized onions, and house mayo.',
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
            description: 'Golden spiced vegetable patty with thousand island dressing, crisp lettuce, and pickles.',
            price: 190.0,
            rating: 4.4,
            ratingCount: 1800,
            isVeg: true,
            isBestseller: false,
            category: 'Burgers',
            imageUrl: 'https://images.unsplash.com/photo-1550547660-d9450f859349?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm2_3',
            restaurantId: 'r2',
            name: 'Peri Peri French Fries',
            description: 'Crispy skin-on potato fries dusted with fiery African peri peri seasoning, served with garlic dip.',
            price: 140.0,
            rating: 4.6,
            ratingCount: 3100,
            isVeg: true,
            isBestseller: true,
            category: 'Starters',
            imageUrl: 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm2_4',
            restaurantId: 'r2',
            name: 'Belgian Chocolate Thickshake',
            description: 'Rich creamy chocolate shake blended with premium dark chocolate gelato and whipped cream.',
            price: 180.0,
            rating: 4.8,
            ratingCount: 2200,
            isVeg: true,
            isBestseller: true,
            category: 'Beverages',
            imageUrl: 'https://images.unsplash.com/photo-1572490122747-3968b75cc699?w=500&auto=format&fit=crop',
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
            description: 'Crispy golden fermented crepe roasted in pure desi cow ghee, filled with spiced mashed potato.',
            price: 95.0,
            rating: 4.9,
            ratingCount: 6500,
            isVeg: true,
            isBestseller: true,
            category: 'Dosa',
            imageUrl: 'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm3_2',
            restaurantId: 'r3',
            name: 'Steamed Idli Vada Combo',
            description: 'Two fluffy steamed rice cakes with one crispy medu vada, served with coconut chutney & piping hot sambar.',
            price: 75.0,
            rating: 4.8,
            ratingCount: 4200,
            isVeg: true,
            isBestseller: true,
            category: 'South Indian',
            imageUrl: 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm3_3',
            restaurantId: 'r3',
            name: 'Authentic Filter Coffee',
            description: 'Freshly brewed decoction blended with frothed whole milk in classic brass dabarah style.',
            price: 40.0,
            rating: 4.9,
            ratingCount: 5100,
            isVeg: true,
            isBestseller: true,
            category: 'Beverages',
            imageUrl: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=500&auto=format&fit=crop',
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
            description: 'Cheese burst base loaded with peri peri chicken, kalamata olives, crunchy jalapenos, and mozzarella.',
            price: 450.0,
            rating: 4.5,
            ratingCount: 1900,
            isVeg: false,
            isBestseller: true,
            category: 'Pizza',
            imageUrl: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm4_2',
            restaurantId: 'r4',
            name: 'Margherita Cheese Burst',
            description: 'Classic tomato concasse, fragrant basil leaves, and overflowing molten cheese.',
            price: 320.0,
            rating: 4.3,
            ratingCount: 1200,
            isVeg: true,
            isBestseller: false,
            category: 'Pizza',
            imageUrl: 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm4_3',
            restaurantId: 'r4',
            name: 'Stuffed Garlic Breadsticks',
            description: 'Freshly baked buttery garlic bread filled with sweet corn and melting cheese.',
            price: 150.0,
            rating: 4.6,
            ratingCount: 2300,
            isVeg: true,
            isBestseller: true,
            category: 'Starters',
            imageUrl: 'https://images.unsplash.com/photo-1619895092538-128341789043?w=500&auto=format&fit=crop',
          ),
        ],
      ),
      Restaurant(
        id: 'r5',
        name: 'Chai Point & Snacks',
        cuisine: 'Chai, Tea, Samosa, Quick Bites',
        rating: 4.5,
        reviewsCount: 12100,
        deliveryTime: '15-20 mins',
        distanceKm: 0.9,
        costForTwo: 180.0,
        offer: '₹30 OFF on ₹150',
        isPromoted: false,
        isPureVeg: true,
        imageUrl: 'https://images.unsplash.com/photo-1576092768241-dec231879fc3?w=800&auto=format&fit=crop',
        address: '12th Main, HAL 2nd Stage, Indiranagar',
        menu: [
          const MenuItem(
            id: 'm5_1',
            restaurantId: 'r5',
            name: 'Ginger Cardamom Dum Chai (Flask)',
            description: 'Hot artisanal steeped milk tea infused with freshly grated adrak and green elaichi (serves 2).',
            price: 120.0,
            rating: 4.8,
            ratingCount: 4500,
            isVeg: true,
            isBestseller: true,
            category: 'Beverages',
            imageUrl: 'https://images.unsplash.com/photo-1576092768241-dec231879fc3?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm5_2',
            restaurantId: 'r5',
            name: 'Punjabi Aloo Samosa (2 Pcs)',
            description: 'Crisp pastry triangles stuffed with spiced potato and peas, served with sweet tamarind and mint chutneys.',
            price: 70.0,
            rating: 4.6,
            ratingCount: 3100,
            isVeg: true,
            isBestseller: true,
            category: 'Starters',
            imageUrl: 'https://images.unsplash.com/photo-1601050690597-df0568f70950?w=500&auto=format&fit=crop',
          ),
        ],
      ),
      Restaurant(
        id: 'r6',
        name: 'Mainland China Express',
        cuisine: 'Chinese, Asian, Dim Sums, Noodles',
        rating: 4.6,
        reviewsCount: 15400,
        deliveryTime: '30-35 mins',
        distanceKm: 3.5,
        costForTwo: 750.0,
        offer: 'Flat 20% OFF',
        isPromoted: true,
        isPureVeg: false,
        imageUrl: 'https://images.unsplash.com/photo-1585032226651-759b368d7246?w=800&auto=format&fit=crop',
        address: 'Church Street, Central Bengaluru',
        menu: [
          const MenuItem(
            id: 'm6_1',
            restaurantId: 'r6',
            name: 'Hakka Noodles with Vegetables',
            description: 'Wok tossed noodles with shredded bell peppers, cabbage, scallions and sesame oil.',
            price: 260.0,
            rating: 4.5,
            ratingCount: 2200,
            isVeg: true,
            isBestseller: true,
            category: 'Main Course',
            imageUrl: 'https://images.unsplash.com/photo-1585032226651-759b368d7246?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm6_2',
            restaurantId: 'r6',
            name: 'Chicken Steamed Dim Sum (6 Pcs)',
            description: 'Translucent dumplings stuffed with minced scallion chicken, served with spicy Sichuan chilli oil.',
            price: 310.0,
            rating: 4.8,
            ratingCount: 3600,
            isVeg: false,
            isBestseller: true,
            category: 'Starters',
            imageUrl: 'https://images.unsplash.com/photo-1541696432-82c6da8ce7bf?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm6_3',
            restaurantId: 'r6',
            name: 'Chilli Paneer Dry',
            description: 'Wok tossed paneer cubes with green chillies, onions, garlic and dark soya sauce.',
            price: 290.0,
            rating: 4.6,
            ratingCount: 1900,
            isVeg: true,
            isBestseller: false,
            category: 'Starters',
            imageUrl: 'https://images.unsplash.com/photo-1567337710282-00832b415979?w=500&auto=format&fit=crop',
          ),
        ],
      ),
      Restaurant(
        id: 'r7',
        name: 'Punjab Grill Express',
        cuisine: 'North Indian, Mughlai, Dal Makhani, Naan',
        rating: 4.5,
        reviewsCount: 11200,
        deliveryTime: '25-30 mins',
        distanceKm: 2.1,
        costForTwo: 550.0,
        offer: '40% OFF up to ₹80',
        isPromoted: false,
        isPureVeg: false,
        imageUrl: 'https://images.unsplash.com/photo-1585937421612-70a008356fbe?w=800&auto=format&fit=crop',
        address: 'Defence Colony, Indiranagar, Bengaluru',
        menu: [
          const MenuItem(
            id: 'm7_1',
            restaurantId: 'r7',
            name: 'Dal Makhani Slow-Cooked',
            description: 'Black lentils slow simmered overnight on charcoal embers with butter, cream and tomatoes.',
            price: 280.0,
            rating: 4.9,
            ratingCount: 4100,
            isVeg: true,
            isBestseller: true,
            category: 'Main Course',
            imageUrl: 'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm7_2',
            restaurantId: 'r7',
            name: 'Butter Chicken Boneless',
            description: 'Tandoori roasted chicken pieces simmered in silky makhani gravy finished with fenugreek.',
            price: 360.0,
            rating: 4.8,
            ratingCount: 3900,
            isVeg: false,
            isBestseller: true,
            category: 'Main Course',
            imageUrl: 'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm7_3',
            restaurantId: 'r7',
            name: 'Garlic Butter Naan',
            description: 'Clay oven baked leavened bread brushed generously with garlic and fresh butter.',
            price: 65.0,
            rating: 4.7,
            ratingCount: 2900,
            isVeg: true,
            isBestseller: false,
            category: 'Breads',
            imageUrl: 'https://images.unsplash.com/photo-1601050690597-df0568f70950?w=500&auto=format&fit=crop',
          ),
        ],
      ),
      Restaurant(
        id: 'r8',
        name: 'Bakingo Cakes & Bakery',
        cuisine: 'Bakery, Cakes, Pastries, Desserts',
        rating: 4.7,
        reviewsCount: 16800,
        deliveryTime: '20-25 mins',
        distanceKm: 1.5,
        costForTwo: 300.0,
        offer: 'Flat ₹40 OFF',
        isPromoted: false,
        isPureVeg: true,
        imageUrl: 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=800&auto=format&fit=crop',
        address: 'HAL Old Airport Road, Bengaluru',
        menu: [
          const MenuItem(
            id: 'm8_1',
            restaurantId: 'r8',
            name: 'Dutch Truffle Chocolate Pastry',
            description: 'Layers of moist chocolate sponge filled and covered with decadent Dutch dark chocolate ganache.',
            price: 130.0,
            rating: 4.9,
            ratingCount: 4800,
            isVeg: true,
            isBestseller: true,
            category: 'Desserts',
            imageUrl: 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=500&auto=format&fit=crop',
          ),
          const MenuItem(
            id: 'm8_2',
            restaurantId: 'r8',
            name: 'Red Velvet Pastry with Cream Cheese',
            description: 'Classic crimson red sponge cake frosted with tangy cream cheese frosting and white crumbs.',
            price: 140.0,
            rating: 4.7,
            ratingCount: 2400,
            isVeg: true,
            isBestseller: true,
            category: 'Desserts',
            imageUrl: 'https://images.unsplash.com/photo-1586788680434-30d324b2d46f?w=500&auto=format&fit=crop',
          ),
        ],
      ),
    ];
    notifyListeners();
  }
}
