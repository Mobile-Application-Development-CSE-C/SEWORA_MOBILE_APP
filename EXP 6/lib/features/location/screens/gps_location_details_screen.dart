import 'package:material_ui/material_ui.dart';
import '../../../core/theme/sewora_colors.dart';
import '../services/location_service.dart';

/// Displays detailed GPS coordinates, accuracy, and reverse-geocoded address.
class GpsLocationDetailsScreen extends StatelessWidget {
  const GpsLocationDetailsScreen({super.key, required this.snapshot});

  final LocationSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final pos = snapshot.position!;
    return Scaffold(
      appBar: AppBar(title: const Text('GPS Location Details')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'GPS Coordinates',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: SeworaColors.textDeepPurple,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _DetailRow('Latitude', pos.latitude.toStringAsFixed(6)),
                    _DetailRow('Longitude', pos.longitude.toStringAsFixed(6)),
                    _DetailRow(
                      'Accuracy',
                      '${pos.accuracy.toStringAsFixed(1)} meters',
                    ),
                    _DetailRow(
                      'Altitude',
                      '${pos.altitude.toStringAsFixed(1)} m',
                    ),
                    _DetailRow(
                      'Speed',
                      '${pos.speed.toStringAsFixed(2)} m/s',
                    ),
                    _DetailRow(
                      'Timestamp',
                      pos.timestamp.toLocal().toString().split('.').first,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Reverse-Geocoded Address',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: SeworaColors.textDeepPurple,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (snapshot.addressError != null)
                      Text(
                        snapshot.addressError!,
                        style: const TextStyle(
                          color: SeworaColors.errorRed,
                          fontSize: 13.5,
                        ),
                      )
                    else ...[
                      _DetailRow('Street', snapshot.street ?? 'N/A'),
                      _DetailRow('Area / Locality', snapshot.area ?? 'N/A'),
                      _DetailRow('City', snapshot.city ?? 'N/A'),
                      _DetailRow('State', snapshot.state ?? 'N/A'),
                      _DetailRow('Postal Code', snapshot.postalCode ?? 'N/A'),
                      _DetailRow('Country', snapshot.country ?? 'N/A'),
                      const Divider(height: 22, color: SeworaColors.borderSoft),
                      Text(
                        snapshot.formattedAddress ?? 'Unavailable',
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: SeworaColors.textDeepPurple,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: SeworaColors.textMutedPurple,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                color: SeworaColors.textDeepPurple,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
