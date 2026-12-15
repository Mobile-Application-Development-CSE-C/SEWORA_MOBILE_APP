import 'package:material_ui/material_ui.dart';

/// Represents one of SEWORA's core stitching service categories.
class StitchingCategory {
  const StitchingCategory({
    required this.id,
    required this.name,
    required this.tagline,
    required this.imageUrl,
    required this.icon,
    required this.accentColor,
    required this.startingPrice,
  });

  final String id;
  final String name;
  final String tagline;
  final String imageUrl;
  final IconData icon;
  final Color accentColor;
  final int startingPrice;
}

/// Workload indicator for a tailor shop.
enum TailorWorkload {
  low('Low Wait', Color(0xFF16A34A)),
  balanced('Balanced', Color(0xFFD97706)),
  high('High Demand', Color(0xFFE64B6C));

  const TailorWorkload(this.label, this.color);
  final String label;
  final Color color;
}

/// Represents a nearby boutique tailor or studio (sample data for UI).
class TailorShop {
  const TailorShop({
    required this.id,
    required this.shopName,
    required this.ownerName,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.distanceKm,
    required this.startingPrice,
    required this.services,
    required this.workload,
    required this.nextAvailableSlot,
    required this.experienceYears,
    required this.completedOrders,
    required this.address,
    required this.bio,
  });

  final String id;
  final String shopName;
  final String ownerName;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final double distanceKm;
  final int startingPrice;
  final List<String> services;
  final TailorWorkload workload;
  final String nextAvailableSlot;
  final int experienceYears;
  final int completedOrders;
  final String address;
  final String bio;
}

/// Status of a customer stitching order.
enum BookingStatus {
  confirmed('Confirmed', 0, Color(0xFFA78BFA)),
  inProgress('Stitching in Progress', 1, Color(0xFFFF6685)),
  readyForTrial('Ready for Trial', 2, Color(0xFFD97706)),
  delivered('Delivered', 3, Color(0xFF16A34A));

  const BookingStatus(this.label, this.stepIndex, this.color);
  final String label;
  final int stepIndex;
  final Color color;

  bool get isUpcoming => this != BookingStatus.delivered;
}

/// Represents a sample customer booking or order.
class CustomerBooking {
  const CustomerBooking({
    required this.id,
    required this.tailorName,
    required this.shopName,
    required this.serviceName,
    required this.bookingDate,
    required this.deliveryDate,
    required this.status,
    required this.amount,
    required this.imageUrl,
    this.notes = '',
  });

  final String id;
  final String tailorName;
  final String shopName;
  final String serviceName;
  final String bookingDate;
  final String deliveryDate;
  final BookingStatus status;
  final int amount;
  final String imageUrl;
  final String notes;
}

/// Represents a saved customer measurement profile.
class MeasurementProfile {
  const MeasurementProfile({
    required this.id,
    required this.profileName,
    required this.garmentType,
    required this.updatedAt,
    required this.measurements,
    required this.accentColor,
    this.notes = '',
  });

  final String id;
  final String profileName;
  final String garmentType;
  final String updatedAt;
  final Map<String, String> measurements;
  final Color accentColor;
  final String notes;
}
