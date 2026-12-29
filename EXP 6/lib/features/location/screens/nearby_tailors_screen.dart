import 'package:material_ui/material_ui.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/sewora_colors.dart';
import '../models/tailor_location.dart';
import '../services/location_service.dart';

/// Lists sample nearby tailor shops sorted by distance from the customer GPS coordinates.
class NearbyTailorsScreen extends StatelessWidget {
  const NearbyTailorsScreen({
    super.key,
    required this.snapshot,
    required this.tailors,
  });

  final LocationSnapshot snapshot;
  final List<TailorLocation> tailors;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Tailor Shops'),
        actions: [
          IconButton(
            tooltip: 'View on map',
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.mapView,
                arguments: MapViewArgs(snapshot: snapshot, tailors: tailors),
              );
            },
            icon: const Icon(Icons.map_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: SeworaColors.accentPeach.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: SeworaColors.accentPeach.withValues(alpha: 0.6),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: SeworaColors.textDeepPurple,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Sample tailor shop records are shown for demonstration. Distances are calculated live from your actual GPS coordinates.',
                      style: TextStyle(
                        fontSize: 12,
                        color: SeworaColors.textDeepPurple,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ...tailors.map(
              (shop) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: SeworaColors.brandGradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.storefront_rounded,
                          color: SeworaColors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              shop.name,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: SeworaColors.textDeepPurple,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              shop.specialty,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: SeworaColors.primaryCoralDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              shop.address,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: SeworaColors.textMutedPurple,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 16,
                                  color: SeworaColors.warningAmber,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  shop.rating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: SeworaColors.textDeepPurple,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: SeworaColors.backgroundCream,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: SeworaColors.borderSoft,
                                    ),
                                  ),
                                  child: Text(
                                    shop.distanceKm != null
                                        ? '${shop.distanceKm!.toStringAsFixed(2)} km'
                                        : '--',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: SeworaColors.primaryCoralPink,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
