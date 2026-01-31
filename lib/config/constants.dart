class AppConstants {
  // App Info
  static const String appName = 'The Birtamode Royal';
  static const String appTagline = 'Experience Royal Dining';
  static const String appVersion = '1.0.0';
  
  // Contact Info
  static const String restaurantPhone = '+977-23-XXXXXX';
  static const String restaurantEmail = 'info@birtamoderoyal.com';
  static const String restaurantAddress = 'Main Road, Birtamode, Jhapa, Nepal';
  static const double restaurantLat = 26.6417;
  static const double restaurantLng = 87.9917;
  
  // Operating Hours
  static const String openingTime = '10:00 AM';
  static const String closingTime = '10:00 PM';
  
  // API Endpoints (when using custom backend)
  static const String baseUrl = 'https://api.birtamoderoyal.com';
  static const String apiVersion = '/api/v1';
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String categoriesCollection = 'categories';
  static const String menuItemsCollection = 'menuItems';
  static const String ordersCollection = 'orders';
  static const String reservationsCollection = 'reservations';
  static const String promosCollection = 'promos';
  static const String reviewsCollection = 'reviews';
  
  // Order Status
  static const String orderPending = 'pending';
  static const String orderConfirmed = 'confirmed';
  static const String orderPreparing = 'preparing';
  static const String orderReady = 'ready';
  static const String orderOutForDelivery = 'out_for_delivery';
  static const String orderDelivered = 'delivered';
  static const String orderCancelled = 'cancelled';
  
  // Reservation Status
  static const String reservationPending = 'pending';
  static const String reservationConfirmed = 'confirmed';
  static const String reservationCancelled = 'cancelled';
  static const String reservationCompleted = 'completed';
  
  // Payment Methods
  static const String paymentCOD = 'cash_on_delivery';
  static const String paymentEsewa = 'esewa';
  static const String paymentKhalti = 'khalti';
  static const String paymentCard = 'card';
  
  // Order Types
  static const String orderTypeDelivery = 'delivery';
  static const String orderTypePickup = 'pickup';
  static const String orderTypeDineIn = 'dine_in';
  
  // Dietary Tags
  static const String tagVegetarian = 'vegetarian';
  static const String tagNonVegetarian = 'non_vegetarian';
  static const String tagVegan = 'vegan';
  static const String tagSpicy = 'spicy';
  static const String tagGlutenFree = 'gluten_free';
  
  // Spice Levels
  static const int spiceMild = 1;
  static const int spiceMedium = 2;
  static const int spiceHot = 3;
  static const int spiceExtraHot = 4;
  
  // Default Values
  static const double deliveryFee = 50.0;
  static const double minOrderAmount = 200.0;
  static const double taxPercentage = 13.0;
  static const int defaultReservationDuration = 90; // minutes
  
  // Loyalty Program
  static const double pointsPerRupee = 0.1; // 1 point per Rs 10
  static const int silverTierPoints = 500;
  static const int goldTierPoints = 2000;
  static const int platinumTierPoints = 5000;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);
  
  // Image Placeholders
  static const String placeholderFood = 'assets/images/placeholder_food.png';
  static const String placeholderUser = 'assets/images/placeholder_user.png';
  static const String logoPath = 'assets/images/logo.png';
  static const String heroImage = 'assets/images/hero.jpg';
}

class AppMessages {
  // Auth Messages
  static const String loginSuccess = 'Welcome back!';
  static const String signupSuccess = 'Account created successfully!';
  static const String logoutSuccess = 'Logged out successfully';
  static const String invalidCredentials = 'Invalid email or password';
  
  // Order Messages
  static const String orderPlaced = 'Order placed successfully!';
  static const String orderCancelled = 'Order has been cancelled';
  static const String emptyCart = 'Your cart is empty';
  
  // Reservation Messages
  static const String reservationSuccess = 'Table reserved successfully!';
  static const String reservationCancelled = 'Reservation cancelled';
  
  // Error Messages
  static const String genericError = 'Something went wrong. Please try again.';
  static const String networkError = 'Please check your internet connection';
  static const String sessionExpired = 'Session expired. Please login again';
}
