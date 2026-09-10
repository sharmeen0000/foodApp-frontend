import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/foodex_provider.dart';
import '../../theme/app_theme.dart';
import '../widgets/veg_indicator.dart';
import 'order_tracking_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  double _selectedTip = 20.0;

  void _showAddressDialog(BuildContext context, FoodExProvider provider) {
    final controller = TextEditingController(text: provider.userProfile.defaultAddress);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Delivery Address'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Enter complete street address...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                provider.updateDeliveryAddress(controller.text.trim());
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodExProvider>();
    final cartItems = provider.cartItems;

    if (cartItems.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Your Cart')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.remove_shopping_cart_outlined, size: 70, color: Colors.grey[400]),
              const SizedBox(height: 16),
              const Text(
                'Your cart is empty!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Explore top restaurants and order delicious food',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Browse Restaurants'),
              ),
            ],
          ),
        ),
      );
    }

    final itemTotal = provider.cartItemTotal;
    final deliveryFee = itemTotal > 500 ? 0.0 : 35.0;
    const platformFee = 7.0;
    final taxes = itemTotal * 0.05;
    final discount = itemTotal >= 400 ? 50.0 : 0.0;
    final grandTotal = itemTotal + deliveryFee + platformFee + taxes + _selectedTip - discount;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(cartItems.first.restaurantName),
            const Text(
              'Estimated delivery in 25-30 mins',
              style: TextStyle(fontSize: 11, color: AppTheme.ratingGreen, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Pay via UPI / Cards', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                  Text(
                    '₹${grandTotal.toInt()}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.textDark),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  final order = provider.placeOrder(tip: _selectedTip);
                  if (order != null) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderTrackingScreen(order: order),
                      ),
                    );
                  }
                },
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('PLACE ORDER'),
                    SizedBox(width: 6),
                    Icon(Icons.arrow_forward, size: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Order items card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ORDER ITEMS',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.0, color: AppTheme.textSubtle),
                  ),
                  const SizedBox(height: 12),
                  ...cartItems.map((c) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            VegIndicator(isVeg: c.menuItem.isVeg),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c.menuItem.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                  Text('₹${c.menuItem.price.toInt()} each', style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                                ],
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: AppTheme.redLight,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, size: 14, color: AppTheme.primaryRed),
                                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                    padding: EdgeInsets.zero,
                                    onPressed: () => provider.removeFromCart(c.menuItem.id),
                                  ),
                                  Text(
                                    '${c.quantity}',
                                    style: const TextStyle(color: AppTheme.primaryRed, fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add, size: 14, color: AppTheme.primaryRed),
                                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                    padding: EdgeInsets.zero,
                                    onPressed: () => provider.addToCart(c.menuItem, c.restaurantId, c.restaurantName),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text('₹${c.totalPrice.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Tip Delivery Partner
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.volunteer_activism, color: AppTheme.primaryRed, size: 18),
                      SizedBox(width: 8),
                      Text('Tip your delivery partner', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text('100% of the tip goes directly to your rider', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                  const SizedBox(height: 12),
                  Row(
                    children: [10.0, 20.0, 30.0, 50.0].map((tip) {
                      final isSelected = _selectedTip == tip;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: InkWell(
                            onTap: () => setState(() => _selectedTip = tip),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? AppTheme.redLight : Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: isSelected ? AppTheme.primaryRed : AppTheme.dividerColor),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '₹${tip.toInt()}',
                                style: TextStyle(
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                  color: isSelected ? AppTheme.primaryRed : AppTheme.textDark,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Delivery Address
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.location_on, color: AppTheme.primaryRed, size: 18),
                          SizedBox(width: 8),
                          Text('Delivery Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                      TextButton(
                        onPressed: () => _showAddressDialog(context, provider),
                        child: const Text('Change', style: TextStyle(color: AppTheme.primaryRed, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  Text(
                    provider.userProfile.defaultAddress,
                    style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Bill Summary Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'BILL SUMMARY',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.0, color: AppTheme.textSubtle),
                  ),
                  const SizedBox(height: 12),
                  _billRow('Item Total', '₹${itemTotal.toInt()}'),
                  _billRow('Delivery Fee', deliveryFee == 0 ? 'FREE' : '₹${deliveryFee.toInt()}', isFree: deliveryFee == 0),
                  _billRow('Platform Fee', '₹${platformFee.toInt()}'),
                  _billRow('GST & Restaurant Taxes (5%)', '₹${taxes.toInt()}'),
                  _billRow('Delivery Tip', '₹${_selectedTip.toInt()}'),
                  if (discount > 0) _billRow('Coupon Discount', '-₹${discount.toInt()}', isDiscount: true),
                  const Divider(color: AppTheme.dividerColor, height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('To Pay', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      Text(
                        '₹${grandTotal.toInt()}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.primaryRed),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _billRow(String label, String value, {bool isDiscount = false, bool isFree = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textMuted)),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: (isDiscount || isFree) ? FontWeight.bold : FontWeight.w500,
              color: (isDiscount || isFree) ? AppTheme.ratingGreen : AppTheme.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
