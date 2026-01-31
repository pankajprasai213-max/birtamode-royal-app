import 'package:cloud_firestore/cloud_firestore.dart';

class Category {
  final String id;
  final String name;
  final String? description;
  final String? imageUrl;
  final int order;
  final bool isActive;

  Category({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    this.order = 0,
    this.isActive = true,
  });

  factory Category.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Category(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'],
      imageUrl: data['imageUrl'],
      order: data['order'] ?? 0,
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'order': order,
      'isActive': isActive,
    };
  }
}

class MenuItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? discountedPrice;
  final String? imageUrl;
  final String categoryId;
  final String categoryName;
  final bool isVegetarian;
  final bool isVegan;
  final int spicyLevel; // 0-4
  final bool isGlutenFree;
  final bool isAvailable;
  final bool isFeatured;
  final bool isPopular;
  final List<String> tags;
  final List<Addon> addons;
  final List<Variant> variants;
  final int prepTimeMinutes;
  final double averageRating;
  final int totalReviews;
  final DateTime createdAt;

  MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.discountedPrice,
    this.imageUrl,
    required this.categoryId,
    this.categoryName = '',
    this.isVegetarian = false,
    this.isVegan = false,
    this.spicyLevel = 0,
    this.isGlutenFree = false,
    this.isAvailable = true,
    this.isFeatured = false,
    this.isPopular = false,
    this.tags = const [],
    this.addons = const [],
    this.variants = const [],
    this.prepTimeMinutes = 15,
    this.averageRating = 0.0,
    this.totalReviews = 0,
    required this.createdAt,
  });

  factory MenuItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MenuItem(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      discountedPrice: data['discountedPrice']?.toDouble(),
      imageUrl: data['imageUrl'],
      categoryId: data['categoryId'] ?? '',
      categoryName: data['categoryName'] ?? '',
      isVegetarian: data['isVegetarian'] ?? false,
      isVegan: data['isVegan'] ?? false,
      spicyLevel: data['spicyLevel'] ?? 0,
      isGlutenFree: data['isGlutenFree'] ?? false,
      isAvailable: data['isAvailable'] ?? true,
      isFeatured: data['isFeatured'] ?? false,
      isPopular: data['isPopular'] ?? false,
      tags: List<String>.from(data['tags'] ?? []),
      addons: (data['addons'] as List<dynamic>?)
              ?.map((a) => Addon.fromMap(a))
              .toList() ??
          [],
      variants: (data['variants'] as List<dynamic>?)
              ?.map((v) => Variant.fromMap(v))
              .toList() ??
          [],
      prepTimeMinutes: data['prepTimeMinutes'] ?? 15,
      averageRating: (data['averageRating'] ?? 0).toDouble(),
      totalReviews: data['totalReviews'] ?? 0,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'discountedPrice': discountedPrice,
      'imageUrl': imageUrl,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'isVegetarian': isVegetarian,
      'isVegan': isVegan,
      'spicyLevel': spicyLevel,
      'isGlutenFree': isGlutenFree,
      'isAvailable': isAvailable,
      'isFeatured': isFeatured,
      'isPopular': isPopular,
      'tags': tags,
      'addons': addons.map((a) => a.toMap()).toList(),
      'variants': variants.map((v) => v.toMap()).toList(),
      'prepTimeMinutes': prepTimeMinutes,
      'averageRating': averageRating,
      'totalReviews': totalReviews,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  double get effectivePrice => discountedPrice ?? price;
  
  bool get hasDiscount => discountedPrice != null && discountedPrice! < price;
  
  double get discountPercentage {
    if (!hasDiscount) return 0;
    return ((price - discountedPrice!) / price) * 100;
  }

  String get spicyIndicator {
    switch (spicyLevel) {
      case 0:
        return '';
      case 1:
        return '🌶️';
      case 2:
        return '🌶️🌶️';
      case 3:
        return '🌶️🌶️🌶️';
      case 4:
        return '🌶️🌶️🌶️🌶️';
      default:
        return '';
    }
  }

  String get dietaryIndicator {
    if (isVegan) return '🌱 Vegan';
    if (isVegetarian) return '🥬 Veg';
    return '🍖 Non-Veg';
  }
}

class Addon {
  final String id;
  final String name;
  final double price;

  Addon({
    required this.id,
    required this.name,
    required this.price,
  });

  factory Addon.fromMap(Map<String, dynamic> map) {
    return Addon(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
    };
  }
}

class Variant {
  final String id;
  final String name;
  final double price;

  Variant({
    required this.id,
    required this.name,
    required this.price,
  });

  factory Variant.fromMap(Map<String, dynamic> map) {
    return Variant(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
    };
  }
}
