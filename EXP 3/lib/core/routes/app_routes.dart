import 'package:material_ui/material_ui.dart';
import '../../features/bookings/screens/booking_list_screen.dart';

/// Standalone routes for EXP 3 (MongoDB Tailor Bookings).
class AppRoutes {
  AppRoutes._();

  static const String bookings = '/bookings';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => const BookingListScreen(),
    );
  }
}
