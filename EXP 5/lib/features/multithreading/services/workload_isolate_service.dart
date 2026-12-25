import 'package:flutter/foundation.dart';

/// Result returned from the background Dart Isolate workload calculation.
class WorkloadComputationResult {
  const WorkloadComputationResult({
    required this.bookingsProcessed,
    required this.totalStitchingHours,
    required this.estimatedRevenue,
    required this.recommendedTailors,
    required this.elapsedMilliseconds,
  });

  final int bookingsProcessed;
  final double totalStitchingHours;
  final double estimatedRevenue;
  final int recommendedTailors;
  final int elapsedMilliseconds;
}

/// Top-level function executed inside a background Dart Isolate via [compute].
WorkloadComputationResult _calculateTailorWorkloadInIsolate(int bookingCount) {
  final stopwatch = Stopwatch()..start();

  double totalHours = 0;
  double totalRevenue = 0;

  // CPU-intensive simulation across tailoring bookings and stitch complexity matrices.
  for (int i = 1; i <= bookingCount; i++) {
    final dressCategory = i % 5;
    final baseHours = switch (dressCategory) {
      0 => 2.5, // Blouse Stitching
      1 => 4.0, // Chudithar Stitching
      2 => 3.5, // Salwar Stitching
      3 => 8.0, // Custom Dress Design
      _ => 12.0, // Bridal Lehenga
    };

    double complexityFactor = 1.0;
    for (int step = 1; step <= 800; step++) {
      complexityFactor += ((i * step) % 17) * 0.00001;
    }

    final hours = baseHours * (complexityFactor > 1.05 ? 1.1 : 1.0);
    totalHours += hours;
    totalRevenue += hours * 320.0;
  }

  stopwatch.stop();
  final recommendedTailors = (totalHours / 40.0).ceil();

  return WorkloadComputationResult(
    bookingsProcessed: bookingCount,
    totalStitchingHours: double.parse(totalHours.toStringAsFixed(1)),
    estimatedRevenue: double.parse(totalRevenue.toStringAsFixed(0)),
    recommendedTailors: recommendedTailors,
    elapsedMilliseconds: stopwatch.elapsedMilliseconds,
  );
}

/// Service that offloads CPU-intensive tailoring workload analysis to a Dart Isolate.
class WorkloadIsolateService {
  WorkloadIsolateService._();

  static Future<WorkloadComputationResult> runWorkloadAnalysis({
    int bookingCount = 25000,
  }) {
    return compute(_calculateTailorWorkloadInIsolate, bookingCount);
  }
}
