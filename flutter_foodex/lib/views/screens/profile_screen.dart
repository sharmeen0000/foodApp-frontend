import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order.dart';
import '../../providers/auth_provider.dart';
import '../../providers/foodex_provider.dart';
import '../../theme/app_theme.dart';
import 'order_tracking_screen.dart';
import 'auth/login_screen.dart';
import 'auth/forgot_password_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showEditProfileDialog(BuildContext context, AuthProvider auth, FoodExProvider provider) {
    final nameCtrl = TextEditingController(text: auth.currentUser?.name ?? provider.userProfile.name);
    final phoneCtrl = TextEditingController(text: auth.currentUser?.phone ?? provider.userProfile.phone);
    final addressCtrl = TextEditingController(text: auth.currentUser?.defaultAddress ?? provider.userProfile.defaultAddress);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Edit Profile & Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: addressCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Default Delivery Address', border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final newName = nameCtrl.text.trim();
              final newPhone = phoneCtrl.text.trim();
              final newAddress = addressCtrl.text.trim();

              auth.updateProfile(name: newName, phone: newPhone, defaultAddress: newAddress);
              provider.updateDeliveryAddress(newAddress);
              provider.updateProfile(newName, auth.currentUser?.email ?? provider.userProfile.email);

              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profile updated successfully!'), backgroundColor: AppTheme.ratingGreen),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<FoodExProvider>();
    final orders = provider.orders;

    final userName = auth.currentUser?.name ?? 'Guest Foodie';
    final userEmail = auth.currentUser?.email ?? 'Not signed in';
    final userPhone = auth.currentUser?.phone ?? '+91 (Guest)';
    final userAddress = auth.currentUser?.defaultAddress ?? provider.userProfile.defaultAddress;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text('My Account', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (auth.isAuthenticated)
            IconButton(
              icon: const Icon(Icons.logout, color: AppTheme.primaryRed),
              tooltip: 'Sign Out',
              onPressed: () {
                _confirmSignOut(context, auth);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // User Profile Card
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: AppTheme.redLight,
                        child: Text(
                          userName.isNotEmpty ? userName[0].toUpperCase() : 'F',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.primaryRed),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                            ),
                            const SizedBox(height: 2),
                            Text(userEmail, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                            Text(userPhone, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                          ],
                        ),
                      ),
                      if (auth.isAuthenticated)
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20, color: AppTheme.primaryRed),
                          onPressed: () => _showEditProfileDialog(context, auth, provider),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(color: AppTheme.dividerColor),
                  const SizedBox(height: 6),

                  // Security & Encryption status
                  Row(
                    children: [
                      const Icon(Icons.verified_user, color: AppTheme.ratingGreen, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        auth.isAuthenticated
                            ? 'Encrypted Account: Salted SHA-256'
                            : 'Guest Session Active',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.ratingGreen,
                        ),
                      ),
                      const Spacer(),
                      if (auth.isAuthenticated)
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ForgotPasswordScreen(initialEmail: auth.currentUser?.email ?? ''),
                              ),
                            );
                          },
                          child: const Text(
                            'Reset Password',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.primaryRed,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Guest Sign In Prompt Card
          if (!auth.isAuthenticated) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.redLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.primaryRed.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.lock_open, color: AppTheme.primaryRed, size: 22),
                      SizedBox(width: 8),
                      Text(
                        'Unlock Full Features',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.primaryRed),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Sign in or register to sync your addresses, track live deliveries, and save favorite dishes.',
                    style: TextStyle(fontSize: 12, color: AppTheme.textDark, height: 1.3),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryRed,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 40),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Log In / Sign Up', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),

          // Saved Addresses Card
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'DEFAULT DELIVERY ADDRESS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: AppTheme.textSubtle,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.ratingGreenLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'PRIMARY',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AppTheme.ratingGreen),
                        ),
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
                      userAddress,
                      style: const TextStyle(fontSize: 13, color: AppTheme.textMuted, height: 1.3),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Past Orders Header
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              'ORDER HISTORY (${orders.length})',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: AppTheme.textSubtle,
              ),
            ),
          ),
          const SizedBox(height: 6),

          if (orders.isEmpty)
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(28.0),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 44, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      const Text('No orders placed yet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 4),
                      const Text(
                        'Your orders and live tracking will appear here',
                        style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            ...orders.map((order) {
              return Card(
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
                          TextButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => OrderTrackingScreen(order: order)),
                              );
                            },
                            icon: const Icon(Icons.near_me, size: 16, color: AppTheme.primaryRed),
                            label: const Text(
                              'Track Order',
                              style: TextStyle(color: AppTheme.primaryRed, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),

          const SizedBox(height: 20),

          // Log Out / Exit Button
          if (auth.isAuthenticated)
            OutlinedButton.icon(
              onPressed: () => _confirmSignOut(context, auth),
              icon: const Icon(Icons.logout, size: 18, color: AppTheme.primaryRed),
              label: const Text('Log Out of FoodEx', style: TextStyle(color: AppTheme.primaryRed, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.primaryRed),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out of FoodEx?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              auth.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryRed, foregroundColor: Colors.white),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }
}
