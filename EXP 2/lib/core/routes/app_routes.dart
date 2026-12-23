import 'package:material_ui/material_ui.dart';
import '../../features/auth/models/user_model.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/bookings/screens/booking_list_screen.dart';
import '../../features/dashboard/screens/customer_dashboard_screen.dart';
import '../../features/landing/screens/landing_screen.dart';
import '../../features/tailor_dashboard/screens/tailor_dashboard_screen.dart';

/// Named route constants and smooth page transitions for SEWORA.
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
      case landing:
        return _buildRoute(const LandingScreen(), settings);
      case login:
        return _buildRoute(const LoginScreen(), settings);
      case register:
        return _buildRoute(const RegisterScreen(), settings);
      case forgotPassword:
        return _buildRoute(const ForgotPasswordScreen(), settings);
      case customerDashboard:
        final user = settings.arguments as UserModel?;
        return _buildRoute(
          CustomerDashboardScreen(user: user),
          settings,
        );
      case tailorDashboard:
        final user = settings.arguments as UserModel?;
        return _buildRoute(
          TailorDashboardScreen(user: user),
          settings,
        );
      case bookings:
        return _buildRoute(const BookingListScreen(), settings);
      default:
        return _buildRoute(const LandingScreen(), settings);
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
