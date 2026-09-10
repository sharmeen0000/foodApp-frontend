import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/foodex_provider.dart';
import '../../theme/app_theme.dart';
import '../widgets/restaurant_card.dart';
import 'restaurant_detail_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodExProvider>();

    final categories = [
      {'name': 'All', 'icon': Icons.all_inclusive},
      {'name': 'Biryani', 'icon': Icons.rice_bowl},
      {'name': 'Burgers', 'icon': Icons.lunch_dining},
      {'name': 'Dosa', 'icon': Icons.breakfast_dining},
      {'name': 'Pizza', 'icon': Icons.local_pizza},
      {'name': 'Starters', 'icon': Icons.tapas},
    ];

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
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
              provider.userProfile.defaultAddress,
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, size: 30, color: AppTheme.textDark),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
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
                        color: AppTheme.primaryRed.withOpacity(0.3),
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
                            '${provider.cartCount} ITEMS',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            '₹${provider.cartItemTotal.toInt()}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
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
                        child: const Row(
                          children: [
                            Text(
                              'View Cart',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                          ],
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
          // Search Box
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
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: TextField(
                  onChanged: (val) => provider.setSearchQuery(val),
                  decoration: const InputDecoration(
                    hintText: 'Restaurant name, cuisine, or dish...',
                    hintStyle: TextStyle(fontSize: 14, color: AppTheme.textSubtle),
                    prefixIcon: Icon(Icons.search, color: AppTheme.primaryRed),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
          ),

          // Categories Carousel
          SliverToBoxAdapter(
            child: SizedBox(
              height: 90,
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
                          width: 50,
                          height: 50,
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

          // Filter Chips
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Rating 4.5+'),
                    selected: provider.filterHighRating,
                    onSelected: (_) => provider.toggleHighRating(),
                    avatar: const Icon(Icons.star, size: 14, color: AppTheme.goldYellow),
                    backgroundColor: Colors.white,
                    selectedColor: AppTheme.redLight,
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Pure Veg'),
                    selected: provider.filterVegOnly,
                    onSelected: (_) => provider.toggleVegOnly(),
                    backgroundColor: Colors.white,
                    selectedColor: AppTheme.ratingGreenLight,
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Fast Delivery'),
                    selected: provider.filterFastDelivery,
                    onSelected: (_) => provider.toggleFastDelivery(),
                    backgroundColor: Colors.white,
                    selectedColor: AppTheme.redLight,
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Offers'),
                    selected: provider.filterOffers,
                    onSelected: (_) => provider.toggleOffers(),
                    avatar: const Icon(Icons.local_offer, size: 14, color: AppTheme.primaryRed),
                    backgroundColor: Colors.white,
                    selectedColor: AppTheme.redLight,
                  ),
                ],
              ),
            ),
          ),

          // Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                '${provider.filteredRestaurants.length} RESTAURANTS AROUND YOU',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: AppTheme.textSubtle,
                ),
              ),
            ),
          ),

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
        ],
      ),
    );
  }
}
