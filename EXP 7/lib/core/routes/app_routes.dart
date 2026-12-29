import 'package:material_ui/material_ui.dart';
import '../../features/messages/screens/message_home_screen.dart';

/// Standalone routes for EXP 7 (Alert Upon Receiving a Message).
class AppRoutes {
  AppRoutes._();

  static const String home = '/';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => const MessageHomeScreen(),
    );
  }
}
