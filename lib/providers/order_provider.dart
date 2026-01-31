import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../models/cart_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../config/constants.dart';

class OrderProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<Order> _orders = [];
  Order? _currentOrder;
  bool _isLoading = false;
  bool _isPlacingOrder = false;
  String? _errorMessage;

  // Getters
  List<Order> get orders => _orders;
  Order? get currentOrder => _currentOrder;
  bool get isLoading => _isLoading;
  bool get isPlacingOrder => _isPlacingOrder;
  String? get errorMessage => _errorMessage;

  List<Order> get activeOrders =>
      _orders.where((order) => order.isActive).toList();

  List<Order> get completedOrders =>
      _orders.where((order) => !order.isActive).toList();

  // Load user orders
  Future<void> loadOrders(String userId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _orders = await _firestoreService.getUserOrders(userId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load orders';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Stream orders for real-time updates
  void streamOrders(String userId) {
    _firestoreService.getUserOrdersStream(userId).listen((orders) {
      _orders = orders;
      notifyListeners();
    });
  }

  // Stream single order for tracking
  void streamOrder(String orderId) {
    _firestoreService.getOrderStream(orderId).listen((order) {
      _currentOrder = order;
      notifyListeners();
    });
  }

  // Place new order
  Future<String?> placeOrder({
    required String userId,
    required String userName,
    required String userPhone,
    required Cart cart,
    required String orderType,
    required String paymentMethod,
    Address? deliveryAddress,
    String? specialInstructions,
  }) async {
    try {
      _isPlacingOrder = true;
      _errorMessage = null;
      notifyListeners();

      final order = Order(
        id: '', // Will be set by Firestore
        userId: userId,
        userName: userName,
        userPhone: userPhone,
        items: cart.items.map((item) => OrderItem(
          menuItemId: item.menuItem.id,
          menuItemName: item.menuItem.name,
          menuItemImage: item.menuItem.imageUrl,
          quantity: item.quantity,
          unitPrice: item.unitPrice,
          totalPrice: item.totalPrice,
          variantName: item.selectedVariant?.name,
          addonNames: item.selectedAddons.map((a) => a.name).toList(),
          specialInstructions: item.specialInstructions,
        )).toList(),
        subtotal: cart.subtotal,
        discount: cart.discount,
        deliveryFee: cart.deliveryFee,
        tax: cart.taxAmount,
        total: cart.total,
        orderType: orderType,
        status: AppConstants.orderPending,
        deliveryAddress: orderType == AppConstants.orderTypeDelivery 
            ? deliveryAddress 
            : null,
        paymentMethod: paymentMethod,
        paymentStatus: paymentMethod == AppConstants.paymentCOD 
            ? 'pending' 
            : 'paid',
        promoCode: cart.promoCode,
        specialInstructions: specialInstructions,
        createdAt: DateTime.now(),
        estimatedMinutes: _estimateDeliveryTime(cart.items.length, orderType),
      );

      final orderId = await _firestoreService.createOrder(order);

      // Add loyalty points
      final points = (cart.total * AppConstants.pointsPerRupee).floor();
      await _firestoreService.addLoyaltyPoints(userId, points);

      _isPlacingOrder = false;
      notifyListeners();
      
      // Start streaming the new order
      streamOrder(orderId);
      
      return orderId;
    } catch (e) {
      _errorMessage = 'Failed to place order. Please try again.';
      _isPlacingOrder = false;
      notifyListeners();
      return null;
    }
  }

  // Cancel order
  Future<bool> cancelOrder(String orderId, String reason) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _firestoreService.cancelOrder(orderId, reason);

      // Update local state
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        // Reload order data
        final updatedOrder = await _firestoreService.getOrder(orderId);
        if (updatedOrder != null) {
          _orders[index] = updatedOrder;
        }
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to cancel order';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Estimate delivery time based on order size and type
  int _estimateDeliveryTime(int itemCount, String orderType) {
    if (orderType == AppConstants.orderTypePickup) {
      return 15 + (itemCount * 3);
    } else if (orderType == AppConstants.orderTypeDineIn) {
      return 20 + (itemCount * 4);
    } else {
      // Delivery
      return 30 + (itemCount * 3);
    }
  }

  // Get order by ID
  Future<Order?> getOrderById(String orderId) async {
    // Check local cache first
    final cachedOrder = _orders.where((o) => o.id == orderId).firstOrNull;
    if (cachedOrder != null) return cachedOrder;

    return await _firestoreService.getOrder(orderId);
  }

  // Clear current order
  void clearCurrentOrder() {
    _currentOrder = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
