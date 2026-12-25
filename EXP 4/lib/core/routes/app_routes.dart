import 'package:material_ui/material_ui.dart';
import '../../features/notifications/screens/notification_screen.dart';

/// Standalone routes for EXP 4 (Notification Manager).
class AppRoutes {
  AppRoutes._();

  static const String notifications = '/';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => const NotificationScreen(),
    );
  }
}
