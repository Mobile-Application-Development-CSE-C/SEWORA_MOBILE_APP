import 'package:material_ui/material_ui.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/sewora_theme.dart';
import 'features/notifications/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.initialize();
  runApp(const SeworaExp4App());
}

/// Standalone entry point for EXP 4 (Notification Manager).
class SeworaExp4App extends StatelessWidget {
  const SeworaExp4App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SEWORA - EXP 4',
      debugShowCheckedModeBanner: false,
      theme: SeworaTheme.lightTheme,
      initialRoute: AppRoutes.notifications,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
