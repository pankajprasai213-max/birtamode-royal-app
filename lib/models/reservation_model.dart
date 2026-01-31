import 'package:cloud_firestore/cloud_firestore.dart';

class Reservation {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final String? userEmail;
  final DateTime date;
  final String time;
  final int partySize;
  final String? tableNumber;
  final String? occasion;
  final String? specialRequests;
  final String status;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final DateTime? cancelledAt;
  final String? cancellationReason;

  Reservation({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    this.userEmail,
    required this.date,
    required this.time,
    required this.partySize,
    this.tableNumber,
    this.occasion,
    this.specialRequests,
    this.status = 'pending',
    required this.createdAt,
    this.confirmedAt,
    this.cancelledAt,
    this.cancellationReason,
  });

  factory Reservation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Reservation(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userPhone: data['userPhone'] ?? '',
      userEmail: data['userEmail'],
      date: (data['date'] as Timestamp).toDate(),
      time: data['time'] ?? '',
      partySize: data['partySize'] ?? 2,
      tableNumber: data['tableNumber'],
      occasion: data['occasion'],
      specialRequests: data['specialRequests'],
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      confirmedAt: data['confirmedAt'] != null
          ? (data['confirmedAt'] as Timestamp).toDate()
          : null,
      cancelledAt: data['cancelledAt'] != null
          ? (data['cancelledAt'] as Timestamp).toDate()
          : null,
      cancellationReason: data['cancellationReason'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'userEmail': userEmail,
      'date': Timestamp.fromDate(date),
      'time': time,
      'partySize': partySize,
      'tableNumber': tableNumber,
      'occasion': occasion,
      'specialRequests': specialRequests,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'confirmedAt': confirmedAt != null ? Timestamp.fromDate(confirmedAt!) : null,
      'cancelledAt': cancelledAt != null ? Timestamp.fromDate(cancelledAt!) : null,
      'cancellationReason': cancellationReason,
    };
  }

  String get statusDisplay {
    switch (status) {
      case 'pending':
        return 'Pending Confirmation';
      case 'confirmed':
        return 'Confirmed';
      case 'cancelled':
        return 'Cancelled';
      case 'completed':
        return 'Completed';
      case 'no_show':
        return 'No Show';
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
      case 'cancelled':
        return '❌';
      case 'completed':
        return '✨';
      case 'no_show':
        return '👻';
      default:
        return '📅';
    }
  }

  bool get canCancel =>
      status == 'pending' || status == 'confirmed';

  bool get isUpcoming =>
      (status == 'pending' || status == 'confirmed') &&
      date.isAfter(DateTime.now().subtract(const Duration(hours: 2)));

  String get formattedDate {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return '${weekdays[date.weekday % 7]}, ${date.day} ${months[date.month - 1]}';
  }

  String get partySizeText {
    return partySize == 1 ? '1 Guest' : '$partySize Guests';
  }
}

class TimeSlot {
  final String time;
  final bool isAvailable;
  final int remainingTables;

  TimeSlot({
    required this.time,
    this.isAvailable = true,
    this.remainingTables = 5,
  });
}

// Predefined occasions
class Occasion {
  static const String birthday = 'birthday';
  static const String anniversary = 'anniversary';
  static const String dateNight = 'date_night';
  static const String businessMeeting = 'business_meeting';
  static const String familyGathering = 'family_gathering';
  static const String celebration = 'celebration';
  static const String other = 'other';

  static List<Map<String, String>> get all => [
        {'value': birthday, 'label': '🎂 Birthday'},
        {'value': anniversary, 'label': '💑 Anniversary'},
        {'value': dateNight, 'label': '💕 Date Night'},
        {'value': businessMeeting, 'label': '💼 Business Meeting'},
        {'value': familyGathering, 'label': '👨‍👩‍👧‍👦 Family Gathering'},
        {'value': celebration, 'label': '🎉 Celebration'},
        {'value': other, 'label': '📝 Other'},
      ];
}
