import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/foodex_provider.dart';
import '../../theme/app_theme.dart';

class FilterSortModal extends StatefulWidget {
  const FilterSortModal({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FilterSortModal(),
    );
  }

  @override
  State<FilterSortModal> createState() => _FilterSortModalState();
}

class _FilterSortModalState extends State<FilterSortModal> {
  int _selectedTabIndex = 0;

  final List<String> _tabs = [
    'Sort By',
    'Rating',
    'Price Range',
    'Delivery Time',
    'More Filters',
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodExProvider>();
    final matchingCount = provider.filteredRestaurants.length;

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.tune, color: AppTheme.primaryRed, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Filters & Sorting',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppTheme.textMuted),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.dividerColor),

          // Main 2-column body (Tabs on left, Options on right - Zomato style)
          Expanded(
            child: Row(
              children: [
                // Left Tabs
                Container(
                  width: 120,
                  color: const Color(0xFFF7F8FA),
                  child: ListView.builder(
                    itemCount: _tabs.length,
                    itemBuilder: (context, index) {
                      final isSelected = _selectedTabIndex == index;
                      final isTabActive = _isTabFilterActive(index, provider);

                      return InkWell(
                        onTap: () => setState(() => _selectedTabIndex = index),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : Colors.transparent,
                            border: Border(
                              left: BorderSide(
                                color: isSelected ? AppTheme.primaryRed : Colors.transparent,
                                width: 4,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _tabs[index],
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                    color: isSelected ? AppTheme.primaryRed : AppTheme.textDark,
                                  ),
                                ),
                              ),
                              if (isTabActive)
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.primaryRed,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const VerticalDivider(width: 1, color: AppTheme.dividerColor),

                // Right Content
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    child: _buildTabContent(context, provider),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppTheme.dividerColor),

          // Bottom Action Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      provider.clearAllFilters();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.textDark,
                      side: const BorderSide(color: AppTheme.dividerColor),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Clear All', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryRed,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: Text(
                      'Apply ($matchingCount)',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _isTabFilterActive(int tabIndex, FoodExProvider provider) {
    switch (tabIndex) {
      case 0:
        return provider.sortOption != SortOption.popularity;
      case 1:
        return provider.ratingFilter != RatingFilter.any;
      case 2:
        return provider.priceFilter != PriceFilter.any;
      case 3:
        return provider.deliveryTimeFilter != DeliveryTimeFilter.any;
      case 4:
        return provider.filterVegOnly || provider.filterOffers;
      default:
        return false;
    }
  }

  Widget _buildTabContent(BuildContext context, FoodExProvider provider) {
    switch (_selectedTabIndex) {
      case 0:
        return _buildSortOptions(provider);
      case 1:
        return _buildRatingOptions(provider);
      case 2:
        return _buildPriceOptions(provider);
      case 3:
        return _buildDeliveryTimeOptions(provider);
      case 4:
        return _buildMoreFilters(provider);
      default:
        return const SizedBox();
    }
  }

  Widget _buildSortOptions(FoodExProvider provider) {
    return ListView(
      children: [
        const Text('SORT RESTAURANTS BY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
        const SizedBox(height: 8),
        _radioOption(
          title: 'Popularity (Default)',
          subtitle: 'Most loved & highest review count',
          isSelected: provider.sortOption == SortOption.popularity,
          onTap: () => provider.setSortOption(SortOption.popularity),
        ),
        _radioOption(
          title: 'Rating: High to Low',
          subtitle: 'Highest customer ratings first',
          isSelected: provider.sortOption == SortOption.ratingHighToLow,
          onTap: () => provider.setSortOption(SortOption.ratingHighToLow),
        ),
        _radioOption(
          title: 'Delivery Time: Fastest First',
          subtitle: 'Fastest doorstep delivery',
          isSelected: provider.sortOption == SortOption.deliveryTimeFastest,
          onTap: () => provider.setSortOption(SortOption.deliveryTimeFastest),
        ),
        _radioOption(
          title: 'Cost: Low to High',
          subtitle: 'Most affordable restaurants first',
          isSelected: provider.sortOption == SortOption.costLowToHigh,
          onTap: () => provider.setSortOption(SortOption.costLowToHigh),
        ),
        _radioOption(
          title: 'Cost: High to Low',
          subtitle: 'Premium & fine dining first',
          isSelected: provider.sortOption == SortOption.costHighToLow,
          onTap: () => provider.setSortOption(SortOption.costHighToLow),
        ),
      ],
    );
  }

  Widget _buildRatingOptions(FoodExProvider provider) {
    return ListView(
      children: [
        const Text('CUSTOMER RATINGS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
        const SizedBox(height: 8),
        _radioOption(
          title: 'Any Rating',
          subtitle: 'Show all ratings',
          isSelected: provider.ratingFilter == RatingFilter.any,
          onTap: () => provider.setRatingFilter(RatingFilter.any),
        ),
        _radioOption(
          title: 'Rated 4.5+ ★',
          subtitle: 'Top rated culinary delights',
          isSelected: provider.ratingFilter == RatingFilter.stars45,
          onTap: () => provider.setRatingFilter(RatingFilter.stars45),
        ),
        _radioOption(
          title: 'Rated 4.0+ ★',
          subtitle: 'Popular and highly rated',
          isSelected: provider.ratingFilter == RatingFilter.stars40,
          onTap: () => provider.setRatingFilter(RatingFilter.stars40),
        ),
        _radioOption(
          title: 'Rated 3.5+ ★',
          subtitle: 'Well regarded places',
          isSelected: provider.ratingFilter == RatingFilter.stars35,
          onTap: () => provider.setRatingFilter(RatingFilter.stars35),
        ),
      ],
    );
  }

  Widget _buildPriceOptions(FoodExProvider provider) {
    return ListView(
      children: [
        const Text('COST FOR TWO (PRICE RANGE)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
        const SizedBox(height: 8),
        _radioOption(
          title: 'Any Price',
          subtitle: 'All price tiers',
          isSelected: provider.priceFilter == PriceFilter.any,
          onTap: () => provider.setPriceFilter(PriceFilter.any),
        ),
        _radioOption(
          title: 'Budget Friendly (< ₹250)',
          subtitle: 'Pocket friendly meals',
          isSelected: provider.priceFilter == PriceFilter.budget,
          onTap: () => provider.setPriceFilter(PriceFilter.budget),
        ),
        _radioOption(
          title: 'Moderate (₹250 - ₹500)',
          subtitle: 'Standard cafe & casual dining',
          isSelected: provider.priceFilter == PriceFilter.moderate,
          onTap: () => provider.setPriceFilter(PriceFilter.moderate),
        ),
        _radioOption(
          title: 'Premium (> ₹500)',
          subtitle: 'Fine dining & gourmet cuisine',
          isSelected: provider.priceFilter == PriceFilter.premium,
          onTap: () => provider.setPriceFilter(PriceFilter.premium),
        ),
      ],
    );
  }

  Widget _buildDeliveryTimeOptions(FoodExProvider provider) {
    return ListView(
      children: [
        const Text('ESTIMATED DELIVERY TIME', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
        const SizedBox(height: 8),
        _radioOption(
          title: 'Any Time',
          subtitle: 'Show all delivery windows',
          isSelected: provider.deliveryTimeFilter == DeliveryTimeFilter.any,
          onTap: () => provider.setDeliveryTimeFilter(DeliveryTimeFilter.any),
        ),
        _radioOption(
          title: 'Under 25 mins',
          subtitle: 'Lightning fast nearby delivery',
          isSelected: provider.deliveryTimeFilter == DeliveryTimeFilter.under25,
          onTap: () => provider.setDeliveryTimeFilter(DeliveryTimeFilter.under25),
        ),
        _radioOption(
          title: 'Under 35 mins',
          subtitle: 'Standard quick delivery',
          isSelected: provider.deliveryTimeFilter == DeliveryTimeFilter.under35,
          onTap: () => provider.setDeliveryTimeFilter(DeliveryTimeFilter.under35),
        ),
      ],
    );
  }

  Widget _buildMoreFilters(FoodExProvider provider) {
    return ListView(
      children: [
        const Text('DIETARY & OFFERS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Pure Veg Only', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          subtitle: const Text('Show exclusively 100% vegetarian restaurants', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
          value: provider.filterVegOnly,
          activeColor: AppTheme.ratingGreen,
          onChanged: (val) => provider.toggleVegOnly(),
        ),
        const Divider(color: AppTheme.dividerColor),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Great Offers & Deals', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          subtitle: const Text('Only restaurants with active discounts & BOGO', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
          value: provider.filterOffers,
          activeColor: AppTheme.primaryRed,
          onChanged: (val) => provider.toggleOffers(),
        ),
      ],
    );
  }

  Widget _radioOption({
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? AppTheme.primaryRed : AppTheme.textSubtle,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isSelected ? AppTheme.primaryRed : AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
