import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/cart_model.dart';
import '../models/menu_item_model.dart';
import '../services/firestore_service.dart';

class CartProvider with ChangeNotifier {
  Cart _cart = Cart();
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  Cart get cart => _cart;
  List<CartItem> get items => _cart.items;
  int get itemCount => _cart.itemCount;
  double get subtotal => _cart.subtotal;
  double get discount => _cart.discount;
  double get deliveryFee => _cart.deliveryFee;
  double get tax => _cart.taxAmount;
  double get total => _cart.total;
  bool get isEmpty => _cart.isEmpty;
  bool get isNotEmpty => _cart.isNotEmpty;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get appliedPromo => _cart.promoCode;

  // Add item to cart
  void addItem({
    required MenuItem menuItem,
    int quantity = 1,
    Variant? variant,
    List<Addon> addons = const [],
    String? specialInstructions,
  }) {
    final cartItem = CartItem(
      id: const Uuid().v4(),
      menuItem: menuItem,
      quantity: quantity,
      selectedVariant: variant,
      selectedAddons: addons,
      specialInstructions: specialInstructions,
    );

    _cart = _cart.addItem(cartItem);
    notifyListeners();
  }

  // Remove item from cart
  void removeItem(String cartItemId) {
    _cart = _cart.removeItem(cartItemId);
    notifyListeners();
  }

  // Update item quantity
  void updateQuantity(String cartItemId, int quantity) {
    _cart = _cart.updateQuantity(cartItemId, quantity);
    notifyListeners();
  }

  // Increment quantity
  void incrementQuantity(String cartItemId) {
    final item = _cart.items.firstWhere((i) => i.id == cartItemId);
    updateQuantity(cartItemId, item.quantity + 1);
  }

  // Decrement quantity
  void decrementQuantity(String cartItemId) {
    final item = _cart.items.firstWhere((i) => i.id == cartItemId);
    updateQuantity(cartItemId, item.quantity - 1);
  }

  // Clear cart
  void clearCart() {
    _cart = Cart();
    notifyListeners();
  }

  // Apply promo code
  Future<bool> applyPromoCode(String code) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final promo = await _firestoreService.validatePromoCode(code);

      if (promo == null) {
        _errorMessage = 'Invalid or expired promo code';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Check minimum order amount
      final minAmount = (promo['minOrderAmount'] ?? 0).toDouble();
      if (subtotal < minAmount) {
        _errorMessage = 'Minimum order amount is Rs. ${minAmount.toStringAsFixed(0)}';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Calculate discount
      double discountAmount;
      if (promo['discountType'] == 'percentage') {
        discountAmount = subtotal * (promo['discountValue'] / 100);
        final maxDiscount = (promo['maxDiscount'] ?? double.infinity).toDouble();
        if (discountAmount > maxDiscount) {
          discountAmount = maxDiscount;
        }
      } else {
        discountAmount = (promo['discountValue'] ?? 0).toDouble();
      }

      _cart = _cart.applyPromo(code.toUpperCase(), discountAmount);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to apply promo code';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Remove promo code
  void removePromoCode() {
    _cart = _cart.removePromo();
    notifyListeners();
  }

  // Check if item exists in cart
  bool hasItem(String menuItemId) {
    return _cart.items.any((i) => i.menuItem.id == menuItemId);
  }

  // Get quantity of specific menu item in cart
  int getItemQuantity(String menuItemId) {
    return _cart.getItemQuantity(menuItemId);
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
