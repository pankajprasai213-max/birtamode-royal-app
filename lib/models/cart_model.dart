import 'menu_item_model.dart';

class CartItem {
  final String id;
  final MenuItem menuItem;
  final int quantity;
  final Variant? selectedVariant;
  final List<Addon> selectedAddons;
  final String? specialInstructions;

  CartItem({
    required this.id,
    required this.menuItem,
    this.quantity = 1,
    this.selectedVariant,
    this.selectedAddons = const [],
    this.specialInstructions,
  });

  double get unitPrice {
    double price = selectedVariant?.price ?? menuItem.effectivePrice;
    for (var addon in selectedAddons) {
      price += addon.price;
    }
    return price;
  }

  double get totalPrice => unitPrice * quantity;

  CartItem copyWith({
    String? id,
    MenuItem? menuItem,
    int? quantity,
    Variant? selectedVariant,
    List<Addon>? selectedAddons,
    String? specialInstructions,
  }) {
    return CartItem(
      id: id ?? this.id,
      menuItem: menuItem ?? this.menuItem,
      quantity: quantity ?? this.quantity,
      selectedVariant: selectedVariant ?? this.selectedVariant,
      selectedAddons: selectedAddons ?? this.selectedAddons,
      specialInstructions: specialInstructions ?? this.specialInstructions,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'menuItemId': menuItem.id,
      'menuItemName': menuItem.name,
      'menuItemImage': menuItem.imageUrl,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
      'selectedVariant': selectedVariant?.toMap(),
      'selectedAddons': selectedAddons.map((a) => a.toMap()).toList(),
      'specialInstructions': specialInstructions,
    };
  }

  String get addonsText {
    if (selectedAddons.isEmpty) return '';
    return selectedAddons.map((a) => a.name).join(', ');
  }

  String get variantText {
    return selectedVariant?.name ?? '';
  }
}

class Cart {
  final List<CartItem> items;
  final String? promoCode;
  final double? promoDiscount;

  Cart({
    this.items = const [],
    this.promoCode,
    this.promoDiscount,
  });

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);

  double get discount => promoDiscount ?? 0;

  double get deliveryFee => subtotal >= 500 ? 0 : 50;

  double get taxAmount => (subtotal - discount) * 0.13; // 13% VAT

  double get total => subtotal - discount + deliveryFee + taxAmount;

  bool get isEmpty => items.isEmpty;

  bool get isNotEmpty => items.isNotEmpty;

  int getItemQuantity(String menuItemId) {
    final item = items.where((i) => i.menuItem.id == menuItemId).firstOrNull;
    return item?.quantity ?? 0;
  }

  Cart copyWith({
    List<CartItem>? items,
    String? promoCode,
    double? promoDiscount,
  }) {
    return Cart(
      items: items ?? this.items,
      promoCode: promoCode ?? this.promoCode,
      promoDiscount: promoDiscount ?? this.promoDiscount,
    );
  }

  Cart addItem(CartItem newItem) {
    final existingIndex = items.indexWhere((i) =>
        i.menuItem.id == newItem.menuItem.id &&
        i.selectedVariant?.id == newItem.selectedVariant?.id &&
        _addonsMatch(i.selectedAddons, newItem.selectedAddons));

    if (existingIndex != -1) {
      final existingItem = items[existingIndex];
      final updatedItems = List<CartItem>.from(items);
      updatedItems[existingIndex] = existingItem.copyWith(
        quantity: existingItem.quantity + newItem.quantity,
      );
      return copyWith(items: updatedItems);
    }

    return copyWith(items: [...items, newItem]);
  }

  Cart removeItem(String cartItemId) {
    return copyWith(
      items: items.where((i) => i.id != cartItemId).toList(),
    );
  }

  Cart updateQuantity(String cartItemId, int newQuantity) {
    if (newQuantity <= 0) {
      return removeItem(cartItemId);
    }

    final updatedItems = items.map((item) {
      if (item.id == cartItemId) {
        return item.copyWith(quantity: newQuantity);
      }
      return item;
    }).toList();

    return copyWith(items: updatedItems);
  }

  Cart clearCart() {
    return Cart();
  }

  Cart applyPromo(String code, double discountAmount) {
    return copyWith(
      promoCode: code,
      promoDiscount: discountAmount,
    );
  }

  Cart removePromo() {
    return Cart(items: items);
  }

  bool _addonsMatch(List<Addon> a, List<Addon> b) {
    if (a.length != b.length) return false;
    final aIds = a.map((x) => x.id).toSet();
    final bIds = b.map((x) => x.id).toSet();
    return aIds.containsAll(bIds) && bIds.containsAll(aIds);
  }

  List<Map<String, dynamic>> toOrderItems() {
    return items.map((i) => i.toMap()).toList();
  }
}
