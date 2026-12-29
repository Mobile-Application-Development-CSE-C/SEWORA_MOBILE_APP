import 'package:latlong2/latlong.dart';

/// Represents a tailoring shop location with optional computed distance.
class TailorLocation {
  const TailorLocation({
    required this.id,
    required this.name,
    required this.address,
    required this.specialty,
    required this.rating,
    required this.latitude,
    required this.longitude,
    this.isSampleData = true,
    this.distanceKm,
  });

  final String id;
  final String name;
  final String address;
  final String specialty;
  final double rating;
  final double latitude;
  final double longitude;

  /// Indicates clearly that the record is sample demonstration data.
  final bool isSampleData;

  /// Distance from the customer's current GPS coordinates in kilometres.
  final double? distanceKm;

  LatLng get latLng => LatLng(latitude, longitude);

  TailorLocation copyWith({double? distanceKm}) {
    return TailorLocation(
      id: id,
      name: name,
      address: address,
      specialty: specialty,
      rating: rating,
      latitude: latitude,
      longitude: longitude,
      isSampleData: isSampleData,
      distanceKm: distanceKm ?? this.distanceKm,
    );
  }

  /// Clearly labelled sample tailor shops with valid coordinates for demo.
  /// These are NOT real businesses.
  static List<TailorLocation> sampleTailorsAround(double baseLat, double baseLng) {
    return [
      TailorLocation(
        id: 'sample-1',
        name: 'StitchCraft Studio (Sample)',
        address: '14 Lotus Arcade, Near Central Square',
        specialty: 'Bridal & Designer Blouses',
        rating: 4.9,
        latitude: baseLat + 0.0085,
        longitude: baseLng + 0.0062,
      ),
      TailorLocation(
        id: 'sample-2',
        name: 'Velvet Thread Boutique (Sample)',
        address: '28 Silk Bazaar Road, 2nd Cross',
        specialty: 'Saree Draping & Lehengas',
        rating: 4.8,
        latitude: baseLat - 0.0112,
        longitude: baseLng + 0.0094,
      ),
      TailorLocation(
        id: 'sample-3',
        name: 'Royal Needle Tailors (Sample)',
        address: '7 Harmony Plaza, Main Avenue',
        specialty: 'Custom Suits & Alterations',
        rating: 4.7,
        latitude: baseLat + 0.0168,
        longitude: baseLng - 0.0105,
      ),
      TailorLocation(
        id: 'sample-4',
        name: 'Aura Bespoke Atelier (Sample)',
        address: '92 Rose Garden Lane',
        specialty: 'Party Wear & Kurtis',
        rating: 4.6,
        latitude: baseLat - 0.0210,
        longitude: baseLng - 0.0142,
      ),
      TailorLocation(
        id: 'sample-5',
        name: 'FineFit Express Tailors (Sample)',
        address: '5 Market View Complex',
        specialty: 'Quick Alterations & Fittings',
        rating: 4.5,
        latitude: baseLat + 0.0042,
        longitude: baseLng - 0.0058,
      ),
    ];
  }
}
