import 'package:material_ui/material_ui.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/sewora_colors.dart';
import '../../../shared/widgets/sewora_logo.dart';
import '../../../shared/widgets/sewora_snackbar.dart';
import '../models/tailor_location.dart';
import '../services/location_service.dart';

/// Main screen for EXP 6: Customer Location Screen.
class CustomerLocationScreen extends StatefulWidget {
  const CustomerLocationScreen({super.key});

  @override
  State<CustomerLocationScreen> createState() => _CustomerLocationScreenState();
}

class _CustomerLocationScreenState extends State<CustomerLocationScreen> {
  final LocationService _locationService = LocationService();

  bool _isLoading = false;
  LocationSnapshot? _snapshot;
  List<TailorLocation> _nearbyTailors = const [];

  Future<void> _detectLocation() async {
    setState(() {
      _isLoading = true;
    });

    final result = await _locationService.detectCurrentLocation();
    if (!mounted) return;

    List<TailorLocation> tailors = const [];
    if (result.hasPosition) {
      tailors = _locationService.computeNearbyTailors(result.position!);
    }

    setState(() {
      _snapshot = result;
      _nearbyTailors = tailors;
      _isLoading = false;
    });

    if (result.errorMessage != null) {
      SeworaSnackBar.showError(context, result.errorMessage!);
    } else if (result.addressError != null) {
      SeworaSnackBar.showError(
        context,
        'GPS found, but address lookup failed.',
      );
    } else {
      SeworaSnackBar.showSuccess(
        context,
        'GPS location & nearby tailors updated!',
      );
    }
  }

  void _openDetails() {
    if (_snapshot == null || !_snapshot!.hasPosition) {
      SeworaSnackBar.showError(
        context,
        'Detect your GPS location first to view details.',
      );
      return;
    }
    Navigator.pushNamed(
      context,
      AppRoutes.gpsDetails,
      arguments: _snapshot,
    );
  }

  void _openMap() {
    if (_snapshot == null || !_snapshot!.hasPosition) {
      SeworaSnackBar.showError(
        context,
        'Detect your GPS location first to open the map.',
      );
      return;
    }
    Navigator.pushNamed(
      context,
      AppRoutes.mapView,
      arguments: MapViewArgs(
        snapshot: _snapshot!,
        tailors: _nearbyTailors,
      ),
    );
  }

  void _openNearbyTailors() {
    if (_snapshot == null || !_snapshot!.hasPosition) {
      SeworaSnackBar.showError(
        context,
        'Detect your GPS location first to find nearby tailors.',
      );
      return;
    }
    Navigator.pushNamed(
      context,
      AppRoutes.nearbyTailors,
      arguments: NearbyTailorsArgs(
        snapshot: _snapshot!,
        tailors: _nearbyTailors,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pos = _snapshot?.position;
    final hasError = _snapshot?.errorMessage != null;

    return Scaffold(
      appBar: AppBar(
        title: const SeworaLogo(iconSize: 32, fontSize: 19),
        actions: [
          IconButton(
            tooltip: 'Refresh location',
            onPressed: _isLoading ? null : _detectLocation,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: SeworaColors.warmHeroGradient,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: SeworaColors.borderSoft),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: SeworaColors.brandGradient,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.location_on_rounded,
                            color: SeworaColors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Customer Location',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: SeworaColors.textDeepPurple,
                                ),
                              ),
                              Text(
                                'EXP 6 • GPS & Nearby Tailors',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: SeworaColors.textMutedPurple,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _detectLocation,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: SeworaColors.white,
                                ),
                              )
                            : const Icon(Icons.my_location_rounded),
                        label: Text(
                          _isLoading
                              ? 'Detecting GPS Location...'
                              : pos == null
                                  ? 'Detect My Location'
                                  : 'Refresh My Location',
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Error / Permission Card
              if (hasError)
                Container(
                  margin: const EdgeInsets.only(bottom: 18),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: SeworaColors.errorRed.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: SeworaColors.errorRed.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            color: SeworaColors.errorRed,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Location Access Issue',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: SeworaColors.errorRed,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _snapshot!.errorMessage!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: SeworaColors.textDeepPurple,
                        ),
                      ),
                      if (_snapshot!.isServiceDisabled ||
                          _snapshot!.isPermissionDeniedForever) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () {
                            if (_snapshot!.isServiceDisabled) {
                              _locationService.openLocationSettings();
                            } else {
                              _locationService.openAppSettings();
                            }
                          },
                          icon: const Icon(Icons.settings_rounded, size: 18),
                          label: Text(
                            _snapshot!.isServiceDisabled
                                ? 'Open Location Settings'
                                : 'Open App Settings',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

              // Current Address & Coordinates Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.place_rounded,
                            color: SeworaColors.primaryCoralPink,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Current Address',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: SeworaColors.textDeepPurple,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _isLoading
                            ? 'Fetching address from GPS coordinates...'
                            : _snapshot?.formattedAddress ??
                                _snapshot?.addressError ??
                                'Tap "Detect My Location" to fetch your live address using device GPS.',
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: SeworaColors.textMutedPurple,
                        ),
                      ),
                      const Divider(height: 24, color: SeworaColors.borderSoft),
                      Row(
                        children: [
                          Expanded(
                            child: _CoordTile(
                              label: 'Latitude',
                              value: pos != null
                                  ? pos.latitude.toStringAsFixed(6)
                                  : '--',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _CoordTile(
                              label: 'Longitude',
                              value: pos != null
                                  ? pos.longitude.toStringAsFixed(6)
                                  : '--',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Explore Location Features',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: SeworaColors.textDeepPurple,
                ),
              ),
              const SizedBox(height: 10),

              _NavCard(
                icon: Icons.gps_fixed_rounded,
                iconBg: SeworaColors.primaryCoralPink,
                title: 'GPS Location Details',
                subtitle: 'Full coordinates, accuracy, street, area & city',
                onTap: _openDetails,
              ),
              const SizedBox(height: 10),
              _NavCard(
                icon: Icons.map_rounded,
                iconBg: SeworaColors.secondaryLavender,
                title: 'Interactive Map View',
                subtitle: 'OpenStreetMap with your marker & tailor shops',
                onTap: _openMap,
              ),
              const SizedBox(height: 10),
              _NavCard(
                icon: Icons.storefront_rounded,
                iconBg: SeworaColors.accentPeach,
                iconColor: SeworaColors.textDeepPurple,
                title: 'Nearby Tailor Shops',
                subtitle: _nearbyTailors.isEmpty
                    ? 'Sorted by distance from your GPS location'
                    : '${_nearbyTailors.length} shops sorted by nearest distance',
                onTap: _openNearbyTailors,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoordTile extends StatelessWidget {
  const _CoordTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: SeworaColors.backgroundCream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SeworaColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: SeworaColors.textMutedPurple,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: SeworaColors.textDeepPurple,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavCard extends StatelessWidget {
  const _NavCard({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor = SeworaColors.white,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: SeworaColors.textDeepPurple,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: SeworaColors.textMutedPurple,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: SeworaColors.textMutedPurple,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
