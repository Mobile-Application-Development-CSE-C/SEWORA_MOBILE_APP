import 'package:material_ui/material_ui.dart';
import '../../features/location/models/tailor_location.dart';
import '../../features/location/screens/customer_location_screen.dart';
import '../../features/location/screens/gps_location_details_screen.dart';
import '../../features/location/screens/map_view_screen.dart';
import '../../features/location/screens/nearby_tailors_screen.dart';
import '../../features/location/services/location_service.dart';

class MapViewArgs {
  const MapViewArgs({required this.snapshot, required this.tailors});
  final LocationSnapshot snapshot;
  final List<TailorLocation> tailors;
}

class NearbyTailorsArgs {
  const NearbyTailorsArgs({required this.snapshot, required this.tailors});
  final LocationSnapshot snapshot;
  final List<TailorLocation> tailors;
}

/// Standalone routes for EXP 6 (GPS Location Information).
class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String gpsDetails = '/gps-details';
  static const String mapView = '/map-view';
  static const String nearbyTailors = '/nearby-tailors';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case gpsDetails:
        final snapshot = settings.arguments! as LocationSnapshot;
        return MaterialPageRoute<dynamic>(
          settings: settings,
          builder: (_) => GpsLocationDetailsScreen(snapshot: snapshot),
        );
      case mapView:
        final args = settings.arguments! as MapViewArgs;
        return MaterialPageRoute<dynamic>(
          settings: settings,
          builder: (_) => MapViewScreen(
            snapshot: args.snapshot,
            tailors: args.tailors,
          ),
        );
      case nearbyTailors:
        final args = settings.arguments! as NearbyTailorsArgs;
        return MaterialPageRoute<dynamic>(
          settings: settings,
          builder: (_) => NearbyTailorsScreen(
            snapshot: args.snapshot,
            tailors: args.tailors,
          ),
        );
      case home:
      default:
        return MaterialPageRoute<dynamic>(
          settings: settings,
          builder: (_) => const CustomerLocationScreen(),
        );
    }
  }
}
