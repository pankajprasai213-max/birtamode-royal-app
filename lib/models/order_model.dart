import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_model.dart';

class Order {
  final String id;
  final String userId;
  final String? userName;
  final String? userPhone;
  final List<OrderItem> items;
  final double subtotal;
  final double discount;
  final double deliveryFee;
  final double tax;
  final double total;
  final String orderType; // delivery, pickup, dine_in
  final String status;
  final Address? deliveryAddress;
  final String paymentMethod;
  final String paymentStatus;
  final String? promoCode;
  final String? specialInstructions;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final DateTime? preparingAt;
  final DateTime? readyAt;
  final DateTime? deliveredAt;
  final DateTime? cancelledAt;
  final String? cancellationReason;
  final int? estimatedMinutes;

  Order({
    required this.id,
    required this.userId,
    this.userName,
    this.userPhone,
    required this.items,
    required this.subtotal,
    this.discount = 0,
    required this.deliveryFee,
    required this.tax,
    required this.total,
    this.orderType = 'delivery',
    this.status = 'pending',
    this.deliveryAddress,
    required this.paymentMethod,
    this.paymentStatus = 'pending',
    this.promoCode,
    this.specialInstructions,
    required this.createdAt,
    this.confirmedAt,
    this.preparingAt,
    this.readyAt,
    this.deliveredAt,
    this.cancelledAt,
    this.cancellationReason,
    this.estimatedMinutes,
  });

  factory Order.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Order(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'],
      userPhone: data['userPhone'],
      items: (data['items'] as List<dynamic>?)
              ?.map((i) => OrderItem.fromMap(i))
              .toList() ??
          [],
      subtotal: (data['subtotal'] ?? 0).toDouble(),
      discount: (data['discount'] ?? 0).toDouble(),
      deliveryFee: (data['deliveryFee'] ?? 0).toDouble(),
      tax: (data['tax'] ?? 0).toDouble(),
      total: (data['total'] ?? 0).toDouble(),
      orderType: data['orderType'] ?? 'delivery',
      status: data['status'] ?? 'pending',
      deliveryAddress: data['deliveryAddress'] != null
          ? Address.fromMap(data['deliveryAddress'])
          : null,
      paymentMethod: data['paymentMethod'] ?? 'cash_on_delivery',
      paymentStatus: data['paymentStatus'] ?? 'pending',
      promoCode: data['promoCode'],
      specialInstructions: data['specialInstructions'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      confirmedAt: data['confirmedAt'] != null
          ? (data['confirmedAt'] as Timestamp).toDate()
          : null,
      preparingAt: data['preparingAt'] != null
          ? (data['preparingAt'] as Timestamp).toDate()
          : null,
      readyAt: data['readyAt'] != null
          ? (data['readyAt'] as Timestamp).toDate()
          : null,
      deliveredAt: data['deliveredAt'] != null
          ? (data['deliveredAt'] as Timestamp).toDate()
          : null,
      cancelledAt: data['cancelledAt'] != null
          ? (data['cancelledAt'] as Timestamp).toDate()
          : null,
      cancellationReason: data['cancellationReason'],
      estimatedMinutes: data['estimatedMinutes'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'items': items.map((i) => i.toMap()).toList(),
      'subtotal': subtotal,
      'discount': discount,
      'deliveryFee': deliveryFee,
      'tax': tax,
      'total': total,
      'orderType': orderType,
      'status': status,
      'deliveryAddress': deliveryAddress?.toMap(),
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'promoCode': promoCode,
      'specialInstructions': specialInstructions,
      'createdAt': Timestamp.fromDate(createdAt),
      'confirmedAt': confirmedAt != null ? Timestamp.fromDate(confirmedAt!) : null,
      'preparingAt': preparingAt != null ? Timestamp.fromDate(preparingAt!) : null,
      'readyAt': readyAt != null ? Timestamp.fromDate(readyAt!) : null,
      'deliveredAt': deliveredAt != null ? Timestamp.fromDate(deliveredAt!) : null,
      'cancelledAt': cancelledAt != null ? Timestamp.fromDate(cancelledAt!) : null,
      'cancellationReason': cancellationReason,
      'estimatedMinutes': estimatedMinutes,
    };
  }

  String get statusDisplay {
    switch (status) {
      case 'pending':
        return 'Order Placed';
      case 'confirmed':
        return 'Confirmed';
      case 'preparing':
        return 'Preparing';
      case 'ready':
        return orderType == 'delivery' ? 'Out for Delivery' : 'Ready for Pickup';
      case 'delivered':
        return orderType == 'delivery' ? 'Delivered' : 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  String get statusEmoji {
    switch (status) {
      case 'pending':
        return '🕐';
      case 'confirmed':
        return '✅';
      case 'preparing':
        return '👨‍🍳';
      case 'ready':
        return orderType == 'delivery' ? '🚗' : '🔔';
      case 'delivered':
        return '✨';
      case 'cancelled':
        return '❌';
      default:
        return '📦';
    }
  }

  int get statusStep {
    switch (status) {
      case 'pending':
        return 0;
      case 'confirmed':
        return 1;
      case 'preparing':
        return 2;
      case 'ready':
        return 3;
      case 'delivered':
        return 4;
      default:
        return 0;
    }
  }

  bool get canCancel => status == 'pending' || status == 'confirmed';

  bool get isActive =>
      status == 'pending' ||
      status == 'confirmed' ||
      status == 'preparing' ||
      status == 'ready';
}

class OrderItem {
  final String menuItemId;
  final String menuItemName;
  final String? menuItemImage;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? variantName;
  final List<String> addonNames;
  final String? specialInstructions;

  OrderItem({
    required this.menuItemId,
    required this.menuItemName,
    this.menuItemImage,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.variantName,
    this.addonNames = const [],
    this.specialInstructions,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      menuItemId: map['menuItemId'] ?? '',
      menuItemName: map['menuItemName'] ?? '',
      menuItemImage: map['menuItemImage'],
      quantity: map['quantity'] ?? 1,
      unitPrice: (map['unitPrice'] ?? 0).toDouble(),
      totalPrice: (map['totalPrice'] ?? 0).toDouble(),
      variantName: map['selectedVariant']?['name'],
      addonNames: (map['selectedAddons'] as List<dynamic>?)
              ?.map((a) => a['name'].toString())
              .toList() ??
          [],
      specialInstructions: map['specialInstructions'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'menuItemId': menuItemId,
      'menuItemName': menuItemName,
      'menuItemImage': menuItemImage,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
      'variantName': variantName,
      'addonNames': addonNames,
      'specialInstructions': specialInstructions,
    };
  }
}
