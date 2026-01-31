import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/auth/otp_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/menu/menu_screen.dart';
import '../screens/menu/item_detail_screen.dart';
import '../screens/cart/cart_screen.dart';
import '../screens/checkout/checkout_screen.dart';
import '../screens/checkout/order_confirmation_screen.dart';
import '../screens/orders/orders_screen.dart';
import '../screens/reservations/reservations_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/main_navigation.dart';

class AppRoutes {
  // Route Names
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String otp = '/otp';
  static const String main = '/main';
  static const String home = '/home';
  static const String menu = '/menu';
  static const String itemDetail = '/item-detail';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderConfirmation = '/order-confirmation';
  static const String orders = '/orders';
  static const String reservation = '/reservation';
  static const String profile = '/profile';

  // Route Generator
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _fadeRoute(const SplashScreen(), settings);
      
      case login:
        return _slideRoute(const LoginScreen(), settings);
      
      case signup:
        return _slideRoute(const SignupScreen(), settings);
      
      case otp:
        final args = settings.arguments as Map<String, dynamic>?;
        return _slideRoute(
          OtpScreen(
            phoneNumber: args?['phoneNumber'] ?? '',
            verificationId: args?['verificationId'] ?? '',
          ),
          settings,
        );
      
      case main:
        return _fadeRoute(const MainNavigation(), settings);
      
      case home:
        return _fadeRoute(const HomeScreen(), settings);
      
      case menu:
        final categoryId = settings.arguments as String?;
        return _slideRoute(MenuScreen(categoryId: categoryId), settings);
      
      case itemDetail:
        final itemId = settings.arguments as String;
        return _slideRoute(ItemDetailScreen(itemId: itemId), settings);
      
      case cart:
        return _slideRoute(const CartScreen(), settings);
      
      case checkout:
        return _slideRoute(const CheckoutScreen(), settings);
      
      case orderConfirmation:
        final orderId = settings.arguments as String;
        return _fadeRoute(OrderConfirmationScreen(orderId: orderId), settings);
      
      case orders:
        return _slideRoute(const OrdersScreen(), settings);
      
      case reservation:
        return _slideRoute(const ReservationsScreen(), settings);
      
      case profile:
        return _slideRoute(const ProfileScreen(), settings);
      
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }

  // Custom Fade Transition
  static PageRouteBuilder _fadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  // Custom Slide Transition
  static PageRouteBuilder _slideRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 350),
    );
  }
}
