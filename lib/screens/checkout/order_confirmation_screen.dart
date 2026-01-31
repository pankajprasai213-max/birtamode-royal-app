import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../config/routes.dart';
import '../../widgets/common/custom_button.dart';

class OrderConfirmationScreen extends StatelessWidget {
  final String orderId;

  const OrderConfirmationScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120, height: 120,
                decoration: BoxDecoration(color: AppTheme.success.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.check_circle, size: 80, color: AppTheme.success),
              ),
              const SizedBox(height: 32),
              const Text('Order Placed!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Your order has been placed successfully', style: TextStyle(fontSize: 16, color: Colors.grey.shade600), textAlign: TextAlign.center),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  children: [
                    const Text('Order ID', style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 4),
                    Text('#${orderId.substring(0, 8).toUpperCase()}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppTheme.primaryGold.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: const Row(
                  children: [
                    Icon(Icons.access_time, color: AppTheme.primaryGold),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Estimated Time', style: TextStyle(color: Colors.grey)),
                          Text('30-45 minutes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              CustomButton(text: 'Track Order', onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.orders)),
              const SizedBox(height: 12),
              CustomButton(text: 'Back to Home', isOutlined: true, onPressed: () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false)),
            ],
          ),
        ),
      ),
    );
  }
}
