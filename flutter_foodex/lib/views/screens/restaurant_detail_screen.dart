import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/restaurant.dart';
import '../../models/menu_item.dart';
import '../../providers/foodex_provider.dart';
import '../../theme/app_theme.dart';
import '../widgets/menu_item_card.dart';
import 'cart_screen.dart';

class RestaurantDetailScreen extends StatefulWidget {
  final Restaurant restaurant;

  const RestaurantDetailScreen({super.key, required this.restaurant});

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> {
  bool _vegOnly = false;
  String _selectedMenuCategory = 'All';
  String _menuSearchQuery = '';
  final TextEditingController _menuSearchController = TextEditingController();

  @override
  void dispose() {
    _menuSearchController.dispose();
    super.dispose();
  }

  void _handleAddToCart(BuildContext context, MenuItem item, FoodExProvider provider) {
    if (provider.isDifferentRestaurant(widget.restaurant.id)) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Replace cart items?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          content: Text(
            'Your cart currently contains dishes from "${provider.currentCartRestaurantName}". '
            'Would you like to discard them and start a new order from "${widget.restaurant.name}"?',
            style: const TextStyle(fontSize: 13, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Keep Current Cart', style: TextStyle(color: AppTheme.textMuted)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                provider.addToCart(item, widget.restaurant.id, widget.restaurant.name, forceClear: true);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Cart reset with ${item.name} from ${widget.restaurant.name}'),
                    backgroundColor: AppTheme.ratingGreen,
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                foregroundColor: Colors.white,
              ),
              child: const Text('Discard & Add'),
            ),
          ],
        ),
      );
    } else {
      provider.addToCart(item, widget.restaurant.id, widget.restaurant.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodExProvider>();

    // Extract unique categories from restaurant menu
    final categoriesSet = <String>{'All'};
    for (var m in widget.restaurant.menu) {
      if (m.category.isNotEmpty) categoriesSet.add(m.category);
    }
    final categoriesList = categoriesSet.toList();

    // Filter menu items
    final filteredMenuItems = widget.restaurant.menu.where((item) {
      if (_vegOnly && !item.isVeg) return false;
      if (_selectedMenuCategory != 'All' && item.category != _selectedMenuCategory) return false;
      if (_menuSearchQuery.trim().isNotEmpty) {
        final q = _menuSearchQuery.trim().toLowerCase();
        final matchesName = item.name.toLowerCase().contains(q);
        final matchesDesc = item.description.toLowerCase().contains(q);
        if (!matchesName && !matchesDesc) return false;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: CustomScrollView(
        slivers: [
          // Collapsible App Bar with Restaurant Banner
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppTheme.textDark, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    icon: const Icon(Icons.share, color: AppTheme.textDark, size: 18),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Sharing ${widget.restaurant.name}...')),
                      );
                    },
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    widget.restaurant.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) => Container(color: Colors.grey[300]),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.35),
                          Colors.transparent,
                          Colors.black.withOpacity(0.6),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Restaurant Header & Info Card
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          widget.restaurant.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.ratingGreen,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Text(
                              '${widget.restaurant.rating}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            const SizedBox(width: 3),
                            const Icon(Icons.star, color: Colors.white, size: 14),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.restaurant.cuisine,
                    style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.restaurant.distanceKm} km • ${widget.restaurant.address}',
                    style: const TextStyle(fontSize: 12, color: AppTheme.textSubtle),
                  ),
                  const SizedBox(height: 12),
                  const Divider(color: AppTheme.dividerColor),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 16, color: AppTheme.textDark),
                      const SizedBox(width: 6),
                      Text(
                        widget.restaurant.deliveryTime,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(width: 20),
                      const Icon(Icons.currency_rupee, size: 16, color: AppTheme.textDark),
                      Text(
                        '₹${widget.restaurant.costForTwo.toInt()} for two',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const Spacer(),
                      if (widget.restaurant.isPureVeg)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.ratingGreenLight,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'PURE VEG',
                            style: TextStyle(
                              color: AppTheme.vegGreen,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),

                  if (widget.restaurant.offer.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.redLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.local_offer, color: AppTheme.primaryRed, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            widget.restaurant.offer,
                            style: const TextStyle(
                              color: AppTheme.primaryRed,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 14),

                  // In-Restaurant Menu Search & Veg Toggle Row
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F4F7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: TextField(
                            controller: _menuSearchController,
                            onChanged: (val) => setState(() => _menuSearchQuery = val),
                            style: const TextStyle(fontSize: 13),
                            decoration: InputDecoration(
                              hintText: 'Search in menu...',
                              hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textSubtle),
                              prefixIcon: const Icon(Icons.search, size: 18, color: AppTheme.textMuted),
                              suffixIcon: _menuSearchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, size: 16, color: AppTheme.textMuted),
                                      onPressed: () {
                                        _menuSearchController.clear();
                                        setState(() => _menuSearchQuery = '');
                                      },
                                    )
                                  : null,
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Row(
                        children: [
                          const Text('Veg', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Switch(
                            value: _vegOnly,
                            activeColor: AppTheme.vegGreen,
                            onChanged: (val) => setState(() => _vegOnly = val),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Menu Category Horizontal Tabs
          if (categoriesList.length > 1)
            SliverToBoxAdapter(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.only(bottom: 8),
                child: SizedBox(
                  height: 38,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: categoriesList.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final cat = categoriesList[idx];
                      final isSelected = _selectedMenuCategory == cat;
                      return ChoiceChip(
                        label: Text(cat, style: const TextStyle(fontSize: 12)),
                        selected: isSelected,
                        selectedColor: AppTheme.primaryRed,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : AppTheme.textDark,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        backgroundColor: const Color(0xFFF2F4F7),
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _selectedMenuCategory = cat);
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
            ),

          // Section Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_selectedMenuCategory.toUpperCase()} ITEMS (${filteredMenuItems.length})',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: AppTheme.textSubtle,
                    ),
                  ),
                  if (_vegOnly || _selectedMenuCategory != 'All' || _menuSearchQuery.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _menuSearchController.clear();
                        setState(() {
                          _vegOnly = false;
                          _selectedMenuCategory = 'All';
                          _menuSearchQuery = '';
                        });
                      },
                      child: const Text(
                        'Clear filter',
                        style: TextStyle(fontSize: 12, color: AppTheme.primaryRed, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Menu Items List
          if (filteredMenuItems.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.no_meals, size: 48, color: Colors.grey[400]),
                      const SizedBox(height: 12),
                      const Text(
                        'No dishes found',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Try clearing your search query or veg toggle.',
                        style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = filteredMenuItems[index];
                    final qty = provider.getItemQuantity(item.id);
                    return MenuItemCard(
                      item: item,
                      quantity: qty,
                      onAdd: () => _handleAddToCart(context, item, provider),
                      onRemove: () => provider.removeFromCart(item.id),
                    );
                  },
                  childCount: filteredMenuItems.length,
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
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
                            '${provider.cartCount} ITEMS ADDED',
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
    );
  }
}
