import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../config/routes.dart';
import '../../config/constants.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _currentStep = 0;
  String _orderType = 'delivery';
  String _paymentMethod = PaymentMethods.cashOnDelivery;
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isPlacingOrder = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Column(
        children: [
          _buildStepper(),
          Expanded(child: _buildStepContent()),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildStepper() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _buildStep(0, 'Delivery', Icons.location_on),
          _buildStepDivider(0),
          _buildStep(1, 'Payment', Icons.payment),
          _buildStepDivider(1),
          _buildStep(2, 'Confirm', Icons.check_circle),
        ],
      ),
    );
  }

  Widget _buildStep(int index, String label, IconData icon) {
    final isActive = _currentStep >= index;
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: isActive ? AppTheme.primaryGold : Colors.grey.shade300,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: isActive ? AppTheme.charcoalDark : Colors.white, size: 20),
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 12, color: isActive ? AppTheme.primaryGold : Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildStepDivider(int beforeIndex) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 20),
        color: _currentStep > beforeIndex ? AppTheme.primaryGold : Colors.grey.shade300,
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0: return _buildDeliveryStep();
      case 1: return _buildPaymentStep();
      case 2: return _buildConfirmStep();
      default: return const SizedBox();
    }
  }

  Widget _buildDeliveryStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Order Type', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildOrderTypeOption('delivery', 'Delivery', Icons.delivery_dining)),
              const SizedBox(width: 12),
              Expanded(child: _buildOrderTypeOption('pickup', 'Pickup', Icons.store)),
            ],
          ),
          const SizedBox(height: 24),
          if (_orderType == 'delivery') ...[
            const Text('Delivery Address', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            CustomTextField(controller: _addressController, label: 'Full Address', prefixIcon: Icons.location_on, maxLines: 3),
          ],
          const SizedBox(height: 24),
          const Text('Special Notes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          CustomTextField(controller: _notesController, label: 'Any special instructions?', maxLines: 2),
        ],
      ),
    );
  }

  Widget _buildOrderTypeOption(String value, String label, IconData icon) {
    final isSelected = _orderType == value;
    return GestureDetector(
      onTap: () => setState(() => _orderType = value),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryGold.withOpacity(0.1) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? AppTheme.primaryGold : Colors.transparent, width: 2),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? AppTheme.primaryGold : Colors.grey, size: 32),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: isSelected ? AppTheme.primaryGold : Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Select Payment Method', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          _buildPaymentOption(PaymentMethods.cashOnDelivery, 'Cash on Delivery', Icons.money),
          _buildPaymentOption(PaymentMethods.esewa, 'eSewa', Icons.account_balance_wallet),
          _buildPaymentOption(PaymentMethods.khalti, 'Khalti', Icons.account_balance_wallet),
          _buildPaymentOption(PaymentMethods.bankTransfer, 'Bank Transfer', Icons.account_balance),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(String value, String label, IconData icon) {
    final isSelected = _paymentMethod == value;
    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryGold.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? AppTheme.primaryGold : Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppTheme.primaryGold : Colors.grey),
            const SizedBox(width: 16),
            Expanded(child: Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: isSelected ? AppTheme.primaryGold : Colors.black))),
            if (isSelected) const Icon(Icons.check_circle, color: AppTheme.primaryGold),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmStep() {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Order Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              ...cart.items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Text('${item.quantity}x', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    Expanded(child: Text(item.menuItem.name)),
                    Text('Rs. ${item.totalPrice.toStringAsFixed(0)}'),
                  ],
                ),
              )),
              const Divider(height: 24),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total'), Text('Rs. ${cart.total.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.primaryGold))]),
              const SizedBox(height: 24),
              _buildInfoRow('Order Type', _orderType == 'delivery' ? 'Delivery' : 'Pickup'),
              if (_orderType == 'delivery') _buildInfoRow('Address', _addressController.text.isEmpty ? 'Not provided' : _addressController.text),
              _buildInfoRow('Payment', _paymentMethod),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: TextStyle(color: Colors.grey.shade600))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (_currentStep > 0)
              Expanded(
                child: CustomButton(
                  text: 'Back',
                  isOutlined: true,
                  onPressed: () => setState(() => _currentStep--),
                ),
              ),
            if (_currentStep > 0) const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: CustomButton(
                text: _currentStep == 2 ? 'Place Order' : 'Continue',
                isLoading: _isPlacingOrder,
                onPressed: _handleNext,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleNext() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    } else {
      _placeOrder();
    }
  }

  Future<void> _placeOrder() async {
    setState(() => _isPlacingOrder = true);
    try {
      final cart = context.read<CartProvider>();
      final auth = context.read<AuthProvider>();
      final orderProvider = context.read<OrderProvider>();

      final orderId = await orderProvider.placeOrder(
        userId: auth.user?.id ?? 'guest',
        items: cart.items,
        subtotal: cart.subtotal,
        discount: cart.discount,
        deliveryFee: cart.deliveryFee,
        tax: cart.tax,
        total: cart.total,
        paymentMethod: _paymentMethod,
        orderType: _orderType,
        deliveryAddress: _orderType == 'delivery' ? _addressController.text : null,
        specialInstructions: _notesController.text.isNotEmpty ? _notesController.text : null,
      );

      if (orderId != null) {
        cart.clearCart();
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(context, AppRoutes.orderConfirmation, (route) => route.isFirst, arguments: orderId);
        }
      }
    } finally {
      if (mounted) setState(() => _isPlacingOrder = false);
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
