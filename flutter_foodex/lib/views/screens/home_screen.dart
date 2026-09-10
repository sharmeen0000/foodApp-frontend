import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/foodex_provider.dart';
import '../../theme/app_theme.dart';
import '../widgets/restaurant_card.dart';
import '../widgets/filter_sort_modal.dart';
import 'restaurant_detail_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'auth/login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodExProvider>();
    final auth = context.watch<AuthProvider>();

    final categories = [
      {'name': 'All', 'icon': Icons.all_inclusive},
      {'name': 'Biryani', 'icon': Icons.rice_bowl},
      {'name': 'Burgers', 'icon': Icons.lunch_dining},
      {'name': 'Dosa', 'icon': Icons.breakfast_dining},
      {'name': 'Pizza', 'icon': Icons.local_pizza},
      {'name': 'Chinese', 'icon': Icons.ramen_dining},
      {'name': 'Starters', 'icon': Icons.tapas},
      {'name': 'Desserts', 'icon': Icons.cake},
      {'name': 'Beverages', 'icon': Icons.local_cafe},
    ];

    final currentAddress = auth.currentUser?.defaultAddress ?? provider.userProfile.defaultAddress;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFC),
      appBar: AppBar(
        toolbarHeight: 70,
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on, color: AppTheme.primaryRed, size: 18),
                const SizedBox(width: 4),
                const Text(
                  'Indiranagar, Bengaluru',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down, color: AppTheme.textDark, size: 20),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              currentAddress,
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.account_circle, size: 32, color: AppTheme.textDark),
                if (auth.isAuthenticated)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppTheme.ratingGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () {
              if (auth.isAuthenticated) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: provider.cartCount > 0
          ? Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: SafeArea(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryRed,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryRed.withOpacity(0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${provider.cartCount} ITEMS IN CART',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            '₹${provider.cartItemTotal.toInt()} plus taxes',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CartScreen()),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            children: [
                              Text(
                                'View Cart',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.arrow_forward, color: Colors.white, size: 16),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : null,
      body: CustomScrollView(
        slivers: [
          // Search Box with instant clear & real-time search
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.dividerColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) {
                    setState(() {});
                    provider.setSearchQuery(val);
                  },
                  decoration: InputDecoration(
                    hintText: 'Search restaurants, cuisines, or dishes...',
                    hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textSubtle),
                    prefixIcon: const Icon(Icons.search, color: AppTheme.primaryRed),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18, color: AppTheme.textMuted),
                            onPressed: () {
                              _searchController.clear();
                              provider.setSearchQuery('');
                              setState(() {});
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
          ),

          // Categories Horizontal Carousel
          SliverToBoxAdapter(
            child: SizedBox(
              height: 94,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, idx) {
                  final cat = categories[idx];
                  final isSelected = provider.selectedCategory == cat['name'];
                  return GestureDetector(
                    onTap: () => provider.selectCategory(cat['name'] as String),
                    child: Column(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.primaryRed : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? AppTheme.primaryRed : AppTheme.dividerColor,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Icon(
                            cat['icon'] as IconData,
                            color: isSelected ? Colors.white : AppTheme.primaryRed,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          cat['name'] as String,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? AppTheme.primaryRed : AppTheme.textDark,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),

          // Robust Filter & Sorting Chips Bar
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  // Full Filter Modal Launcher
                  ActionChip(
                    avatar: const Icon(Icons.tune, size: 16, color: AppTheme.textDark),
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Filters', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        if (provider.activeFiltersCount > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppTheme.primaryRed,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${provider.activeFiltersCount}',
                              style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ],
                    ),
                    backgroundColor: provider.activeFiltersCount > 0 ? AppTheme.redLight : Colors.white,
                    side: BorderSide(
                      color: provider.activeFiltersCount > 0 ? AppTheme.primaryRed : AppTheme.dividerColor,
                    ),
                    onPressed: () => FilterSortModal.show(context),
                  ),
                  const SizedBox(width: 8),

                  // Sort Chip
                  ActionChip(
                    avatar: const Icon(Icons.sort, size: 16, color: AppTheme.textDark),
                    label: Text(
                      _getSortLabel(provider.sortOption),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: provider.sortOption != SortOption.popularity ? FontWeight.bold : FontWeight.normal,
                        color: provider.sortOption != SortOption.popularity ? AppTheme.primaryRed : AppTheme.textDark,
                      ),
                    ),
                    backgroundColor: provider.sortOption != SortOption.popularity ? AppTheme.redLight : Colors.white,
                    side: BorderSide(
                      color: provider.sortOption != SortOption.popularity ? AppTheme.primaryRed : AppTheme.dividerColor,
                    ),
                    onPressed: () => FilterSortModal.show(context),
                  ),
                  const SizedBox(width: 8),

                  // Pure Veg Chip
                  FilterChip(
                    label: const Text('Pure Veg', style: TextStyle(fontSize: 12)),
                    selected: provider.filterVegOnly,
                    onSelected: (_) => provider.toggleVegOnly(),
                    avatar: const Icon(Icons.eco, size: 14, color: AppTheme.vegGreen),
                    backgroundColor: Colors.white,
                    selectedColor: AppTheme.ratingGreenLight,
                    side: BorderSide(
                      color: provider.filterVegOnly ? AppTheme.vegGreen : AppTheme.dividerColor,
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Rating 4.0+ Chip
                  FilterChip(
                    label: const Text('Rating 4.0+', style: TextStyle(fontSize: 12)),
                    selected: provider.ratingFilter == RatingFilter.stars40 || provider.ratingFilter == RatingFilter.stars45,
                    onSelected: (selected) {
                      provider.setRatingFilter(selected ? RatingFilter.stars40 : RatingFilter.any);
                    },
                    avatar: const Icon(Icons.star, size: 14, color: AppTheme.goldYellow),
                    backgroundColor: Colors.white,
                    selectedColor: AppTheme.redLight,
                    side: BorderSide(
                      color: provider.ratingFilter != RatingFilter.any ? AppTheme.primaryRed : AppTheme.dividerColor,
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Fast Delivery Chip (< 25 min)
                  FilterChip(
                    label: const Text('Under 25 mins', style: TextStyle(fontSize: 12)),
                    selected: provider.deliveryTimeFilter == DeliveryTimeFilter.under25,
                    onSelected: (selected) {
                      provider.setDeliveryTimeFilter(selected ? DeliveryTimeFilter.under25 : DeliveryTimeFilter.any);
                    },
                    avatar: const Icon(Icons.flash_on, size: 14, color: AppTheme.primaryRed),
                    backgroundColor: Colors.white,
                    selectedColor: AppTheme.redLight,
                    side: BorderSide(
                      color: provider.deliveryTimeFilter == DeliveryTimeFilter.under25 ? AppTheme.primaryRed : AppTheme.dividerColor,
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Budget Friendly (< ₹250)
                  FilterChip(
                    label: const Text('Under ₹250', style: TextStyle(fontSize: 12)),
                    selected: provider.priceFilter == PriceFilter.budget,
                    onSelected: (selected) {
                      provider.setPriceFilter(selected ? PriceFilter.budget : PriceFilter.any);
                    },
                    backgroundColor: Colors.white,
                    selectedColor: AppTheme.redLight,
                    side: BorderSide(
                      color: provider.priceFilter == PriceFilter.budget ? AppTheme.primaryRed : AppTheme.dividerColor,
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Great Offers Chip
                  FilterChip(
                    label: const Text('Offers', style: TextStyle(fontSize: 12)),
                    selected: provider.filterOffers,
                    onSelected: (_) => provider.toggleOffers(),
                    avatar: const Icon(Icons.local_offer, size: 14, color: AppTheme.primaryRed),
                    backgroundColor: Colors.white,
                    selectedColor: AppTheme.redLight,
                    side: BorderSide(
                      color: provider.filterOffers ? AppTheme.primaryRed : AppTheme.dividerColor,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Restaurant List Section Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${provider.filteredRestaurants.length} RESTAURANTS AROUND YOU',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: AppTheme.textSubtle,
                    ),
                  ),
                  if (provider.activeFiltersCount > 0 || provider.searchQuery.isNotEmpty || provider.selectedCategory != 'All')
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        provider.clearAllFilters();
                      },
                      child: const Text(
                        'Reset Filters',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.primaryRed,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Empty Search / Filter State
          if (provider.filteredRestaurants.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      const Text(
                        'No restaurants found',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'We couldn\'t find any restaurants or dishes matching your search and filter criteria.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: AppTheme.textMuted, height: 1.4),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () {
                          _searchController.clear();
                          provider.clearAllFilters();
                        },
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Reset All Filters'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryRed,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            // Restaurant List
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final restaurant = provider.filteredRestaurants[index];
                    return RestaurantCard(
                      restaurant: restaurant,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RestaurantDetailScreen(restaurant: restaurant),
                          ),
                        );
                      },
                    );
                  },
                  childCount: provider.filteredRestaurants.length,
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }

  String _getSortLabel(SortOption option) {
    switch (option) {
      case SortOption.ratingHighToLow:
        return 'Rating: High to Low';
      case SortOption.deliveryTimeFastest:
        return 'Fastest Delivery';
      case SortOption.costLowToHigh:
        return 'Cost: Low to High';
      case SortOption.costHighToLow:
        return 'Cost: High to Low';
      case SortOption.popularity:
      default:
        return 'Sort';
    }
  }
}
