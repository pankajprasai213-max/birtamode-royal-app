import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../config/routes.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/loading_indicator.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile'), actions: [
        IconButton(icon: const Icon(Icons.settings), onPressed: () {}),
      ]),
      body: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          if (auth.isLoading) return const LoadingIndicator();
          if (!auth.isAuthenticated) return _buildGuestView(context);
          return _buildProfileView(context, auth);
        },
      ),
    );
  }

  Widget _buildGuestView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 100, height: 100, decoration: BoxDecoration(color: AppTheme.primaryGold.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.person_outline, size: 50, color: AppTheme.primaryGold)),
            const SizedBox(height: 24),
            const Text('Welcome, Guest', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Sign in to access your profile', style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 24),
            CustomButton(text: 'Sign In', onPressed: () => Navigator.pushNamed(context, AppRoutes.login), width: 200),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileView(BuildContext context, AuthProvider auth) {
    final user = auth.user!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
            child: Column(
              children: [
                CircleAvatar(radius: 40, backgroundColor: AppTheme.primaryGold, child: Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U', style: const TextStyle(fontSize: 32, color: Colors.white))),
                const SizedBox(height: 16),
                Text(user.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(user.email, style: TextStyle(color: Colors.grey.shade600)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(color: AppTheme.primaryGold.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, size: 18, color: AppTheme.primaryGold),
                      const SizedBox(width: 4),
                      Text('${user.loyaltyPoints} Points', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildMenuSection('Account', [
            _MenuItem(icon: Icons.person, title: 'Edit Profile', onTap: () {}),
            _MenuItem(icon: Icons.location_on, title: 'Saved Addresses', onTap: () {}),
            _MenuItem(icon: Icons.payment, title: 'Payment Methods', onTap: () {}),
          ]),
          const SizedBox(height: 16),
          _buildMenuSection('Orders & Rewards', [
            _MenuItem(icon: Icons.receipt_long, title: 'My Orders', onTap: () => Navigator.pushNamed(context, AppRoutes.orders)),
            _MenuItem(icon: Icons.table_bar, title: 'Reservations', onTap: () => Navigator.pushNamed(context, AppRoutes.reservation)),
            _MenuItem(icon: Icons.card_giftcard, title: 'Loyalty Program', onTap: () {}, trailing: const Text('${0} pts', style: TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold))),
          ]),
          const SizedBox(height: 16),
          _buildMenuSection('Support', [
            _MenuItem(icon: Icons.help, title: 'Help Center', onTap: () {}),
            _MenuItem(icon: Icons.info, title: 'About', onTap: () {}),
          ]),
          const SizedBox(height: 24),
          CustomButton(text: 'Sign Out', isOutlined: true, backgroundColor: AppTheme.error, onPressed: () => _confirmSignOut(context, auth)),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildMenuSection(String title, List<_MenuItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(left: 4, bottom: 8), child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.grey))),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5)]),
          child: Column(children: items.map((item) => ListTile(leading: Icon(item.icon, color: AppTheme.primaryGold), title: Text(item.title), trailing: item.trailing ?? const Icon(Icons.chevron_right), onTap: item.onTap)).toList()),
        ),
      ],
    );
  }

  void _confirmSignOut(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () { auth.signOut(); Navigator.pop(ctx); }, child: const Text('Sign Out', style: TextStyle(color: AppTheme.error))),
        ],
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Widget? trailing;
  _MenuItem({required this.icon, required this.title, required this.onTap, this.trailing});
}
