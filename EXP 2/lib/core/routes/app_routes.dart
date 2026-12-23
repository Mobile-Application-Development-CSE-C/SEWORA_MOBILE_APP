import 'package:material_ui/material_ui.dart';
import '../../features/dashboard/screens/customer_dashboard_screen.dart';
import '../../features/tailor_dashboard/screens/tailor_dashboard_screen.dart';

/// Standalone routes for EXP 2 (Customer & Tailor Dashboards).
class AppRoutes {
  AppRoutes._();

  static const String landing = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String customerDashboard = '/customer-dashboard';
  static const String tailorDashboard = '/tailor-dashboard';
  static const String bookings = '/bookings';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case tailorDashboard:
        return _buildRoute(const TailorDashboardScreen(), settings);
      case customerDashboard:
      default:
        return _buildRoute(const CustomerDashboardScreen(), settings);
    }
  }

  static PageRouteBuilder<dynamic> _buildRoute(
    Widget page,
    RouteSettings settings,
  ) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
