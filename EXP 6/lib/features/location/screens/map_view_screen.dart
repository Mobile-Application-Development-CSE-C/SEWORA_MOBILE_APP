import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/sewora_colors.dart';
import '../models/tailor_location.dart';
import '../services/location_service.dart';

/// Displays an interactive OpenStreetMap showing customer GPS marker and nearby tailors.
class MapViewScreen extends StatefulWidget {
  const MapViewScreen({
    super.key,
    required this.snapshot,
    required this.tailors,
  });

  final LocationSnapshot snapshot;
  final List<TailorLocation> tailors;

  @override
  State<MapViewScreen> createState() => _MapViewScreenState();
}

class _MapViewScreenState extends State<MapViewScreen> {
  final MapController _mapController = MapController();
  double _currentZoom = 14.0;
  TailorLocation? _selectedTailor;

  LatLng get _customerLatLng => LatLng(
        widget.snapshot.position!.latitude,
        widget.snapshot.position!.longitude,
      );

  void _zoomBy(double delta) {
    final nextZoom = (_currentZoom + delta).clamp(4.0, 18.0);
    setState(() {
      _currentZoom = nextZoom;
    });
    _mapController.move(_mapController.camera.center, nextZoom);
  }

  void _recenter() {
    _mapController.move(_customerLatLng, 14.5);
    setState(() {
      _currentZoom = 14.5;
      _selectedTailor = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[
      Marker(
        point: _customerLatLng,
        width: 48,
        height: 48,
        child: const Tooltip(
          message: 'Your current GPS location',
          child: Icon(
            Icons.my_location_rounded,
            color: SeworaColors.primaryCoralPink,
            size: 36,
          ),
        ),
      ),
      ...widget.tailors.map(
        (shop) => Marker(
          point: shop.latLng,
          width: 42,
          height: 42,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedTailor = shop;
              });
            },
            child: const Icon(
              Icons.storefront_rounded,
              color: SeworaColors.secondaryLavender,
              size: 32,
            ),
          ),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Map View'),
        actions: [
          IconButton(
            tooltip: 'Center on my location',
            onPressed: _recenter,
            icon: const Icon(Icons.my_location_rounded),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _customerLatLng,
              initialZoom: _currentZoom,
              onPositionChanged: (camera, _) {
                _currentZoom = camera.zoom;
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.sewora.exp6',
              ),
              MarkerLayer(markers: markers),
            ],
          ),
          // Zoom controls
          Positioned(
            right: 14,
            bottom: _selectedTailor != null ? 150 : 28,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'zoom_in',
                  backgroundColor: SeworaColors.white,
                  foregroundColor: SeworaColors.textDeepPurple,
                  onPressed: () => _zoomBy(1.0),
                  child: const Icon(Icons.add_rounded),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'zoom_out',
                  backgroundColor: SeworaColors.white,
                  foregroundColor: SeworaColors.textDeepPurple,
                  onPressed: () => _zoomBy(-1.0),
                  child: const Icon(Icons.remove_rounded),
                ),
              ],
            ),
          ),
          if (_selectedTailor != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 20,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.storefront_rounded,
                        color: SeworaColors.primaryCoralPink,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _selectedTailor!.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: SeworaColors.textDeepPurple,
                              ),
                            ),
                            Text(
                              _selectedTailor!.address,
                              style: const TextStyle(
                                fontSize: 12,
                                color: SeworaColors.textMutedPurple,
                              ),
                            ),
                            if (_selectedTailor!.distanceKm != null)
                              Text(
                                '${_selectedTailor!.distanceKm!.toStringAsFixed(2)} km away',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: SeworaColors.primaryCoralDark,
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _selectedTailor = null),
                        icon: const Icon(Icons.close_rounded, size: 20),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
