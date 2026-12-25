import 'package:material_ui/material_ui.dart';
import '../../features/multithreading/screens/multithreading_screen.dart';

/// Standalone routes for EXP 5 (Multithreading).
class AppRoutes {
  AppRoutes._();

  static const String multithreading = '/';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => const MultithreadingScreen(),
    );
  }
}
