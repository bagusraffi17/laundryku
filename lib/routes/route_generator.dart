import 'package:flutter/material.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/home/home_screen.dart';
import '../features/orders/screens/order_list_screen.dart';
import '../features/orders/screens/new_order_screen.dart';
import '../features/orders/screens/order_detail_screen.dart';
import '../features/payments/screens/payment_list_screen.dart';
import '../features/payments/screens/payment_record_screen.dart';
import '../features/analytics/screens/analytics_screen.dart';
import '../features/customers/screens/add_customer_screen.dart';
import 'app_routes.dart';

/// Route generator untuk handle navigation
class RouteGenerator {
  RouteGenerator._();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
        );

      case AppRoutes.home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        );

      case AppRoutes.orders:
        return MaterialPageRoute(
          builder: (_) => const OrderListScreen(),
        );

      case AppRoutes.newOrder:
        return MaterialPageRoute(
          builder: (_) => const NewOrderScreen(),
        );

      case AppRoutes.orderDetail:
        final orderId = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => OrderDetailScreen(orderId: orderId),
        );

      case AppRoutes.payments:
        return MaterialPageRoute(
          builder: (_) => const PaymentListScreen(),
        );

      case AppRoutes.paymentRecord:
        final orderId = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => PaymentRecordScreen(orderId: orderId),
        );

      case AppRoutes.analytics:
        return MaterialPageRoute(
          builder: (_) => const AnalyticsScreen(),
        );

      case AppRoutes.addCustomer:
        return MaterialPageRoute(
          builder: (_) => const AddCustomerScreen(),
        );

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
}
