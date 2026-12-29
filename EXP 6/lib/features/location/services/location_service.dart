import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../models/tailor_location.dart';

/// Result object holding GPS position, reverse-geocoded address, and errors.
class LocationSnapshot {
  const LocationSnapshot({
    this.position,
    this.formattedAddress,
    this.street,
    this.area,
    this.city,
    this.state,
    this.postalCode,
    this.country,
    this.errorMessage,
    this.addressError,
    this.isPermissionDeniedForever = false,
    this.isServiceDisabled = false,
  });

  final Position? position;
  final String? formattedAddress;
  final String? street;
  final String? area;
  final String? city;
  final String? state;
  final String? postalCode;
  final String? country;
  final String? errorMessage;
  final String? addressError;
  final bool isPermissionDeniedForever;
  final bool isServiceDisabled;

  bool get hasPosition => position != null;
}

/// Service wrapping Geolocator and Geocoding for actual device GPS access.
class LocationService {
  /// Requests location permission, checks GPS service, and returns current position
  /// along with a reverse-geocoded readable address.
  Future<LocationSnapshot> detectCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const LocationSnapshot(
        isServiceDisabled: true,
        errorMessage:
            'GPS / Location services are disabled. Please enable Location in your device settings and try again.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return const LocationSnapshot(
          errorMessage:
              'Location permission was denied. Please grant location access to detect your GPS coordinates.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return const LocationSnapshot(
        isPermissionDeniedForever: true,
        errorMessage:
            'Location permission is permanently denied. Please open App Settings and enable location permission.',
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      String? street;
      String? area;
      String? city;
      String? state;
      String? postalCode;
      String? country;
      String? formattedAddress;
      String? addressError;

      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          street = place.street?.trim();
          area = (place.subLocality?.trim().isNotEmpty ?? false)
              ? place.subLocality!.trim()
              : place.thoroughfare?.trim();
          city = place.locality?.trim();
          state = place.administrativeArea?.trim();
          postalCode = place.postalCode?.trim();
          country = place.country?.trim();

          final parts = <String>[
            if (street != null && street.isNotEmpty) street,
            if (area != null && area.isNotEmpty) area,
            if (city != null && city.isNotEmpty) city,
            if (state != null && state.isNotEmpty) state,
            if (postalCode != null && postalCode.isNotEmpty) postalCode,
            if (country != null && country.isNotEmpty) country,
          ];
          formattedAddress = parts.isNotEmpty
              ? parts.join(', ')
              : 'Address details unavailable for these coordinates.';
        } else {
          addressError = 'No address found for the detected coordinates.';
        }
      } catch (e) {
        addressError = 'Reverse geocoding failed: $e';
      }

      return LocationSnapshot(
        position: position,
        street: street,
        area: area,
        city: city,
        state: state,
        postalCode: postalCode,
        country: country,
        formattedAddress: formattedAddress,
        addressError: addressError,
      );
    } catch (e) {
      return LocationSnapshot(
        errorMessage: 'Failed to retrieve GPS location: $e',
      );
    }
  }

  /// Calculates distance in kilometres from customer GPS coordinates to each
  /// tailor shop and returns them sorted by nearest first.
  List<TailorLocation> computeNearbyTailors(Position customerPosition) {
    final samples = TailorLocation.sampleTailorsAround(
      customerPosition.latitude,
      customerPosition.longitude,
    );

    final withDistances = samples.map((shop) {
      final meters = Geolocator.distanceBetween(
        customerPosition.latitude,
        customerPosition.longitude,
        shop.latitude,
        shop.longitude,
      );
      return shop.copyWith(distanceKm: meters / 1000.0);
    }).toList();

    withDistances.sort(
      (a, b) => (a.distanceKm ?? double.infinity)
          .compareTo(b.distanceKm ?? double.infinity),
    );
    return withDistances;
  }

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  Future<bool> openAppSettings() => Geolocator.openAppSettings();
}
