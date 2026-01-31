import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/menu_item_model.dart';
import '../models/order_model.dart';
import '../models/reservation_model.dart';
import '../models/user_model.dart';
import '../config/constants.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============ CATEGORIES ============

  Stream<List<Category>> getCategoriesStream() {
    return _firestore
        .collection(AppConstants.categoriesCollection)
        .where('isActive', isEqualTo: true)
        .orderBy('order')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Category.fromFirestore(doc)).toList());
  }

  Future<List<Category>> getCategories() async {
    final snapshot = await _firestore
        .collection(AppConstants.categoriesCollection)
        .where('isActive', isEqualTo: true)
        .orderBy('order')
        .get();
    return snapshot.docs.map((doc) => Category.fromFirestore(doc)).toList();
  }

  // ============ MENU ITEMS ============

  Stream<List<MenuItem>> getMenuItemsStream({String? categoryId}) {
    Query query = _firestore
        .collection(AppConstants.menuItemsCollection)
        .where('isAvailable', isEqualTo: true);

    if (categoryId != null) {
      query = query.where('categoryId', isEqualTo: categoryId);
    }

    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => MenuItem.fromFirestore(doc)).toList());
  }

  Future<List<MenuItem>> getMenuItems({String? categoryId}) async {
    Query query = _firestore
        .collection(AppConstants.menuItemsCollection)
        .where('isAvailable', isEqualTo: true);

    if (categoryId != null) {
      query = query.where('categoryId', isEqualTo: categoryId);
    }

    final snapshot = await query.get();
    return snapshot.docs.map((doc) => MenuItem.fromFirestore(doc)).toList();
  }

  Future<List<MenuItem>> getFeaturedItems() async {
    final snapshot = await _firestore
        .collection(AppConstants.menuItemsCollection)
        .where('isAvailable', isEqualTo: true)
        .where('isFeatured', isEqualTo: true)
        .limit(10)
        .get();
    return snapshot.docs.map((doc) => MenuItem.fromFirestore(doc)).toList();
  }

  Future<List<MenuItem>> getPopularItems() async {
    final snapshot = await _firestore
        .collection(AppConstants.menuItemsCollection)
        .where('isAvailable', isEqualTo: true)
        .where('isPopular', isEqualTo: true)
        .limit(10)
        .get();
    return snapshot.docs.map((doc) => MenuItem.fromFirestore(doc)).toList();
  }

  Future<MenuItem?> getMenuItem(String itemId) async {
    final doc = await _firestore
        .collection(AppConstants.menuItemsCollection)
        .doc(itemId)
        .get();
    if (doc.exists) {
      return MenuItem.fromFirestore(doc);
    }
    return null;
  }

  Future<List<MenuItem>> searchMenuItems(String query) async {
    // Firestore doesn't support full-text search natively
    // This is a simple implementation; for production, use Algolia or similar
    final snapshot = await _firestore
        .collection(AppConstants.menuItemsCollection)
        .where('isAvailable', isEqualTo: true)
        .get();

    final items = snapshot.docs.map((doc) => MenuItem.fromFirestore(doc)).toList();
    final searchLower = query.toLowerCase();

    return items.where((item) {
      return item.name.toLowerCase().contains(searchLower) ||
          item.description.toLowerCase().contains(searchLower) ||
          item.tags.any((tag) => tag.toLowerCase().contains(searchLower));
    }).toList();
  }

  // ============ ORDERS ============

  Future<String> createOrder(Order order) async {
    final docRef = await _firestore
        .collection(AppConstants.ordersCollection)
        .add(order.toFirestore());
    return docRef.id;
  }

  Stream<List<Order>> getUserOrdersStream(String userId) {
    return _firestore
        .collection(AppConstants.ordersCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Order.fromFirestore(doc)).toList());
  }

  Future<List<Order>> getUserOrders(String userId) async {
    final snapshot = await _firestore
        .collection(AppConstants.ordersCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => Order.fromFirestore(doc)).toList();
  }

  Stream<Order?> getOrderStream(String orderId) {
    return _firestore
        .collection(AppConstants.ordersCollection)
        .doc(orderId)
        .snapshots()
        .map((doc) => doc.exists ? Order.fromFirestore(doc) : null);
  }

  Future<Order?> getOrder(String orderId) async {
    final doc = await _firestore
        .collection(AppConstants.ordersCollection)
        .doc(orderId)
        .get();
    if (doc.exists) {
      return Order.fromFirestore(doc);
    }
    return null;
  }

  Future<void> cancelOrder(String orderId, String reason) async {
    await _firestore
        .collection(AppConstants.ordersCollection)
        .doc(orderId)
        .update({
      'status': AppConstants.orderCancelled,
      'cancelledAt': FieldValue.serverTimestamp(),
      'cancellationReason': reason,
    });
  }

  // ============ RESERVATIONS ============

  Future<String> createReservation(Reservation reservation) async {
    final docRef = await _firestore
        .collection(AppConstants.reservationsCollection)
        .add(reservation.toFirestore());
    return docRef.id;
  }

  Stream<List<Reservation>> getUserReservationsStream(String userId) {
    return _firestore
        .collection(AppConstants.reservationsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Reservation.fromFirestore(doc))
            .toList());
  }

  Future<List<Reservation>> getUserReservations(String userId) async {
    final snapshot = await _firestore
        .collection(AppConstants.reservationsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => Reservation.fromFirestore(doc))
        .toList();
  }

  Future<void> cancelReservation(String reservationId, String reason) async {
    await _firestore
        .collection(AppConstants.reservationsCollection)
        .doc(reservationId)
        .update({
      'status': AppConstants.reservationCancelled,
      'cancelledAt': FieldValue.serverTimestamp(),
      'cancellationReason': reason,
    });
  }

  // Check available time slots for a date
  Future<List<TimeSlot>> getAvailableTimeSlots(DateTime date) async {
    // Get all reservations for the date
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final snapshot = await _firestore
        .collection(AppConstants.reservationsCollection)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('date', isLessThan: Timestamp.fromDate(endOfDay))
        .where('status', whereIn: ['pending', 'confirmed'])
        .get();

    // Count reservations per time slot
    final reservationCounts = <String, int>{};
    for (var doc in snapshot.docs) {
      final time = doc.data()['time'] as String;
      reservationCounts[time] = (reservationCounts[time] ?? 0) + 1;
    }

    // Generate time slots (10 AM to 10 PM)
    const maxTablesPerSlot = 10;
    final slots = <TimeSlot>[];
    
    for (var hour = 10; hour <= 21; hour++) {
      for (var minute in [0, 30]) {
        final time = '${hour > 12 ? hour - 12 : hour}:${minute.toString().padLeft(2, '0')} ${hour >= 12 ? 'PM' : 'AM'}';
        final count = reservationCounts[time] ?? 0;
        slots.add(TimeSlot(
          time: time,
          isAvailable: count < maxTablesPerSlot,
          remainingTables: maxTablesPerSlot - count,
        ));
      }
    }

    return slots;
  }

  // ============ USER ============

  Future<void> addUserAddress(String userId, Address address) async {
    await _firestore.collection(AppConstants.usersCollection).doc(userId).update({
      'addresses': FieldValue.arrayUnion([address.toMap()]),
    });
  }

  Future<void> removeUserAddress(String userId, String addressId) async {
    final userDoc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .get();
    
    if (userDoc.exists) {
      final addresses = List<Map<String, dynamic>>.from(
        userDoc.data()?['addresses'] ?? [],
      );
      addresses.removeWhere((a) => a['id'] == addressId);
      
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({'addresses': addresses});
    }
  }

  Future<void> addLoyaltyPoints(String userId, int points) async {
    await _firestore.collection(AppConstants.usersCollection).doc(userId).update({
      'loyaltyPoints': FieldValue.increment(points),
    });

    // Check and update tier
    final userDoc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .get();
    
    if (userDoc.exists) {
      final totalPoints = userDoc.data()?['loyaltyPoints'] ?? 0;
      String newTier = 'bronze';
      
      if (totalPoints >= AppConstants.platinumTierPoints) {
        newTier = 'platinum';
      } else if (totalPoints >= AppConstants.goldTierPoints) {
        newTier = 'gold';
      } else if (totalPoints >= AppConstants.silverTierPoints) {
        newTier = 'silver';
      }
      
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({'loyaltyTier': newTier});
    }
  }

  // ============ PROMOS ============

  Future<Map<String, dynamic>?> validatePromoCode(String code) async {
    final snapshot = await _firestore
        .collection(AppConstants.promosCollection)
        .where('code', isEqualTo: code.toUpperCase())
        .where('isActive', isEqualTo: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    final promo = snapshot.docs.first.data();
    final expiresAt = (promo['expiresAt'] as Timestamp?)?.toDate();
    
    if (expiresAt != null && expiresAt.isBefore(DateTime.now())) {
      return null; // Expired
    }

    return {
      'id': snapshot.docs.first.id,
      'code': promo['code'],
      'discountType': promo['discountType'], // 'percentage' or 'fixed'
      'discountValue': promo['discountValue'],
      'minOrderAmount': promo['minOrderAmount'],
      'maxDiscount': promo['maxDiscount'],
    };
  }
}
