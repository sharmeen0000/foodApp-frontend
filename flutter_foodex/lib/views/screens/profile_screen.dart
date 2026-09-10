import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order.dart';
import '../../providers/foodex_provider.dart';
import '../../theme/app_theme.dart';
import 'order_tracking_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showEditProfileDialog(BuildContext context, FoodExProvider provider) {
    final nameCtrl = TextEditingController(text: provider.userProfile.name);
    final emailCtrl = TextEditingController(text: provider.userProfile.email);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: 'Email Address', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              provider.updateProfile(nameCtrl.text.trim(), emailCtrl.text.trim());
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
    final user = provider.userProfile;
    final orders = provider.orders;

    return Scaffold(
      appBar: AppBar(title: const Text('My Account')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // User Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppTheme.redLight,
                    child: const Icon(Icons.person, size: 36, color: AppTheme.primaryRed),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text(user.email, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                        Text(user.phone, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20, color: AppTheme.primaryRed),
                    onPressed: () => _showEditProfileDialog(context, provider),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Firebase Cloud sync banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.goldYellow.withOpacity(0.5)),
            ),
            child: const Row(
              children: [
                Icon(Icons.cloud_done, color: Color(0xFFE65100), size: 24),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cloud Sync Enabled',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFE65100)),
                      ),
                      Text(
                        'Compatible with Firebase Auth & Cloud Firestore DB for iOS and Android sync.',
                        style: TextStyle(fontSize: 11, color: AppTheme.textDark),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Saved Addresses
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'SAVED ADDRESSES',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.0, color: AppTheme.textSubtle),
                      ),
                      Text(
                        'DEFAULT',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.ratingGreen),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Row(
                    children: [
                      Icon(Icons.home, color: AppTheme.primaryRed, size: 18),
                      SizedBox(width: 8),
                      Text('Home', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 26, top: 4),
                    child: Text(
                      user.defaultAddress,
                      style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Past Orders Section
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              'PAST ORDERS (${orders.length})',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.0, color: AppTheme.textSubtle),
            ),
          ),
          const SizedBox(height: 6),

          if (orders.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(28.0),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 40, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      const Text('No orders placed yet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const Text('Your past orders will appear here', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                    ],
                  ),
                ),
              ),
            )
          else
            ...orders.map((order) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(order.restaurantName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: order.status == OrderStatus.delivered
                                  ? AppTheme.ratingGreenLight
                                  : AppTheme.redLight,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              order.status.title,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: order.status == OrderStatus.delivered
                                    ? AppTheme.ratingGreen
                                    : AppTheme.primaryRed,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        order.items.map((i) => '${i.quantity}x ${i.name}').join(', '),
                        style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Divider(color: AppTheme.dividerColor, height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('₹${order.grandTotal.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => OrderTrackingScreen(order: order)),
                              );
                            },
                            child: const Text('Track Order', style: TextStyle(color: AppTheme.primaryRed, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
