import 'package:material_ui/material_ui.dart';

/// Order lifecycle statuses in SEWORA Tailor Dashboard.
enum TailorOrderStatus {
  requestReceived('request_received', 'Request Received', 0, Color(0xFFA78BFA)),
  quoted('quoted', 'Quotation Sent', 0, Color(0xFFD97706)),
  accepted('accepted', 'Accepted', 1, Color(0xFF3B82F6)),
  stitchingStarted('stitching_started', 'Stitching Started', 2, Color(0xFFFF6685)),
  readyForDelivery('ready_for_delivery', 'Ready for Delivery', 3, Color(0xFFE64B6C)),
  completed('completed', 'Completed', 4, Color(0xFF16A34A)),
  rejected('rejected', 'Rejected', -1, Color(0xFFDC2626));

  const TailorOrderStatus(
    this.apiValue,
    this.label,
    this.progressStep,
    this.color,
  );

  final String apiValue;
  final String label;
  final int progressStep;
  final Color color;

  static TailorOrderStatus fromApi(String? raw) {
    for (final value in TailorOrderStatus.values) {
      if (value.apiValue == raw) return value;
    }
    return TailorOrderStatus.requestReceived;
  }

  bool get isRequestTab =>
      this == TailorOrderStatus.requestReceived ||
      this == TailorOrderStatus.quoted;

  bool get isActiveOrder =>
      this == TailorOrderStatus.accepted ||
      this == TailorOrderStatus.stitchingStarted ||
      this == TailorOrderStatus.readyForDelivery;

  bool get isOrderManagementTab =>
      isActiveOrder ||
      this == TailorOrderStatus.completed ||
      this == TailorOrderStatus.requestReceived;
}

/// Price and delivery quotation sent by the tailor to the customer.
class OrderQuotation {
  const OrderQuotation({
    this.quotedPrice,
    this.estimatedDeliveryDate,
    this.additionalInstructions = '',
    this.sentAt,
    this.customerDecision = 'pending',
    this.respondedAt,
  });

  final double? quotedPrice;
  final DateTime? estimatedDeliveryDate;
  final String additionalInstructions;
  final DateTime? sentAt;
  final String customerDecision;
  final DateTime? respondedAt;

  factory OrderQuotation.fromJson(Map<String, dynamic> json) {
    return OrderQuotation(
      quotedPrice: (json['quotedPrice'] as num?)?.toDouble(),
      estimatedDeliveryDate: json['estimatedDeliveryDate'] != null
          ? DateTime.tryParse(json['estimatedDeliveryDate'].toString())
          : null,
      additionalInstructions:
          (json['additionalInstructions'] ?? '').toString(),
      sentAt: json['sentAt'] != null
          ? DateTime.tryParse(json['sentAt'].toString())
          : null,
      customerDecision: (json['customerDecision'] ?? 'pending').toString(),
      respondedAt: json['respondedAt'] != null
          ? DateTime.tryParse(json['respondedAt'].toString())
          : null,
    );
  }
}

/// Represents a customer booking request or confirmed stitching order.
class TailorOrderModel {
  const TailorOrderModel({
    required this.id,
    required this.orderCode,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    required this.customerAvatar,
    required this.category,
    required this.garmentType,
    required this.designImage,
    required this.measurements,
    required this.specialInstructions,
    required this.requestedDeliveryDate,
    required this.estimatedHours,
    required this.status,
    required this.amountQuoted,
    required this.amountReceived,
    required this.paymentStatus,
    this.quotation,
    this.scheduledDate,
    this.createdAt,
  });

  final String id;
  final String orderCode;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final String customerAvatar;
  final String category;
  final String garmentType;
  final String designImage;
  final Map<String, String> measurements;
  final String specialInstructions;
  final DateTime requestedDeliveryDate;
  final double estimatedHours;
  final OrderQuotation? quotation;
  final TailorOrderStatus status;
  final double amountQuoted;
  final double amountReceived;
  final String paymentStatus;
  final DateTime? scheduledDate;
  final DateTime? createdAt;

  DateTime get effectiveDeliveryDate =>
      quotation?.estimatedDeliveryDate ??
      scheduledDate ??
      requestedDeliveryDate;

  bool get isOverdue {
    if (status == TailorOrderStatus.completed ||
        status == TailorOrderStatus.rejected) {
      return false;
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(
      effectiveDeliveryDate.year,
      effectiveDeliveryDate.month,
      effectiveDeliveryDate.day,
    );
    return due.isBefore(today);
  }

  bool get isUrgent {
    if (status == TailorOrderStatus.completed ||
        status == TailorOrderStatus.rejected ||
        isOverdue) {
      return false;
    }
    final diff = effectiveDeliveryDate.difference(DateTime.now()).inHours;
    return diff >= 0 && diff <= 48;
  }

  factory TailorOrderModel.fromJson(Map<String, dynamic> json) {
    final rawMeasurements = json['measurements'];
    final Map<String, String> parsedMeasurements = {};
    if (rawMeasurements is Map) {
      rawMeasurements.forEach((k, v) {
        parsedMeasurements[k.toString()] = v.toString();
      });
    }

    return TailorOrderModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      orderCode: (json['orderCode'] ?? 'SEW-000').toString(),
      customerName: (json['customerName'] ?? 'Customer').toString(),
      customerPhone: (json['customerPhone'] ?? '').toString(),
      customerEmail: (json['customerEmail'] ?? '').toString(),
      customerAvatar: (json['customerAvatar'] ?? '').toString(),
      category: (json['category'] ?? 'Stitching').toString(),
      garmentType: (json['garmentType'] ?? 'Basic Blouse').toString(),
      designImage: (json['designImage'] ?? '').toString(),
      measurements: parsedMeasurements,
      specialInstructions: (json['specialInstructions'] ?? '').toString(),
      requestedDeliveryDate: DateTime.tryParse(
            (json['requestedDeliveryDate'] ?? '').toString(),
          ) ??
          DateTime.now().add(const Duration(days: 3)),
      estimatedHours: (json['estimatedHours'] as num?)?.toDouble() ?? 2.0,
      quotation: json['quotation'] is Map<String, dynamic>
          ? OrderQuotation.fromJson(json['quotation'] as Map<String, dynamic>)
          : null,
      status: TailorOrderStatus.fromApi(json['status']?.toString()),
      amountQuoted: (json['amountQuoted'] as num?)?.toDouble() ?? 0.0,
      amountReceived: (json['amountReceived'] as num?)?.toDouble() ?? 0.0,
      paymentStatus: (json['paymentStatus'] ?? 'unpaid').toString(),
      scheduledDate: json['scheduledDate'] != null
          ? DateTime.tryParse(json['scheduledDate'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

/// Tailor studio profile and capacity settings.
class TailorProfileModel {
  const TailorProfileModel({
    required this.id,
    required this.tailorName,
    required this.shopName,
    required this.shopLocation,
    required this.contactPhone,
    required this.contactEmail,
    required this.profilePhoto,
    required this.services,
    required this.startingPrices,
    required this.dailyWorkingHours,
    required this.dailyCapacity,
    required this.isAvailable,
    required this.garmentComplexityHours,
  });

  final String id;
  final String tailorName;
  final String shopName;
  final String shopLocation;
  final String contactPhone;
  final String contactEmail;
  final String profilePhoto;
  final List<String> services;
  final Map<String, double> startingPrices;
  final double dailyWorkingHours;
  final int dailyCapacity;
  final bool isAvailable;
  final Map<String, double> garmentComplexityHours;

  factory TailorProfileModel.fromJson(Map<String, dynamic> json) {
    final prices = <String, double>{};
    if (json['startingPrices'] is Map) {
      (json['startingPrices'] as Map).forEach((k, v) {
        if (v is num) prices[k.toString()] = v.toDouble();
      });
    }

    final complexity = <String, double>{};
    if (json['garmentComplexityHours'] is Map) {
      (json['garmentComplexityHours'] as Map).forEach((k, v) {
        if (v is num) complexity[k.toString()] = v.toDouble();
      });
    }

    final rawServices = json['services'];
    final services = rawServices is List
        ? rawServices.map((e) => e.toString()).toList()
        : <String>[];

    return TailorProfileModel(
      id: (json['id'] ?? '').toString(),
      tailorName: (json['tailorName'] ?? 'Master Tailor').toString(),
      shopName: (json['shopName'] ?? 'SEWORA Studio').toString(),
      shopLocation: (json['shopLocation'] ?? '').toString(),
      contactPhone: (json['contactPhone'] ?? '').toString(),
      contactEmail: (json['contactEmail'] ?? '').toString(),
      profilePhoto: (json['profilePhoto'] ?? '').toString(),
      services: services,
      startingPrices: prices,
      dailyWorkingHours: (json['dailyWorkingHours'] as num?)?.toDouble() ?? 8.0,
      dailyCapacity: (json['dailyCapacity'] as num?)?.toInt() ?? 4,
      isAvailable: json['isAvailable'] != false,
      garmentComplexityHours: complexity,
    );
  }

  Map<String, dynamic> toUpdateJson() => {
        'tailorName': tailorName,
        'shopName': shopName,
        'shopLocation': shopLocation,
        'contactPhone': contactPhone,
        'contactEmail': contactEmail,
        'profilePhoto': profilePhoto,
        'services': services,
        'startingPrices': startingPrices,
        'dailyWorkingHours': dailyWorkingHours,
        'dailyCapacity': dailyCapacity,
        'isAvailable': isAvailable,
        'garmentComplexityHours': garmentComplexityHours,
      };

  TailorProfileModel copyWith({
    String? tailorName,
    String? shopName,
    String? shopLocation,
    String? contactPhone,
    String? contactEmail,
    String? profilePhoto,
    List<String>? services,
    Map<String, double>? startingPrices,
    double? dailyWorkingHours,
    int? dailyCapacity,
    bool? isAvailable,
    Map<String, double>? garmentComplexityHours,
  }) {
    return TailorProfileModel(
      id: id,
      tailorName: tailorName ?? this.tailorName,
      shopName: shopName ?? this.shopName,
      shopLocation: shopLocation ?? this.shopLocation,
      contactPhone: contactPhone ?? this.contactPhone,
      contactEmail: contactEmail ?? this.contactEmail,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      services: services ?? this.services,
      startingPrices: startingPrices ?? this.startingPrices,
      dailyWorkingHours: dailyWorkingHours ?? this.dailyWorkingHours,
      dailyCapacity: dailyCapacity ?? this.dailyCapacity,
      isAvailable: isAvailable ?? this.isAvailable,
      garmentComplexityHours:
          garmentComplexityHours ?? this.garmentComplexityHours,
    );
  }
}

/// Daily workload breakdown item.
class DailyWorkloadItem {
  const DailyWorkloadItem({
    required this.date,
    required this.assignedHours,
    required this.remainingHours,
    required this.orderCount,
    required this.isOverloaded,
    required this.orders,
  });

  final String date;
  final double assignedHours;
  final double remainingHours;
  final int orderCount;
  final bool isOverloaded;
  final List<TailorOrderModel> orders;

  factory DailyWorkloadItem.fromJson(Map<String, dynamic> json) {
    final rawOrders = json['orders'] as List? ?? [];
    return DailyWorkloadItem(
      date: (json['date'] ?? '').toString(),
      assignedHours: (json['assignedHours'] as num?)?.toDouble() ?? 0.0,
      remainingHours: (json['remainingHours'] as num?)?.toDouble() ?? 0.0,
      orderCount: (json['orderCount'] as num?)?.toInt() ?? 0,
      isOverloaded: json['isOverloaded'] == true,
      orders: rawOrders
          .whereType<Map<String, dynamic>>()
          .map(TailorOrderModel.fromJson)
          .toList(),
    );
  }
}

/// Workload summary returned by `/api/tailor/workload`.
class WorkloadSummaryModel {
  const WorkloadSummaryModel({
    required this.dailyWorkingHours,
    required this.dailyCapacity,
    required this.todayWorkloadHours,
    required this.todayRemainingHours,
    required this.overloadedDays,
    required this.dailyWorkload,
    required this.garmentComplexityHours,
  });

  final double dailyWorkingHours;
  final int dailyCapacity;
  final double todayWorkloadHours;
  final double todayRemainingHours;
  final List<String> overloadedDays;
  final List<DailyWorkloadItem> dailyWorkload;
  final Map<String, double> garmentComplexityHours;

  factory WorkloadSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawDaily = json['dailyWorkload'] as List? ?? [];
    final rawOverloaded = json['overloadedDays'] as List? ?? [];
    final complexity = <String, double>{};
    if (json['garmentComplexityHours'] is Map) {
      (json['garmentComplexityHours'] as Map).forEach((k, v) {
        if (v is num) complexity[k.toString()] = v.toDouble();
      });
    }

    return WorkloadSummaryModel(
      dailyWorkingHours: (json['dailyWorkingHours'] as num?)?.toDouble() ?? 8.0,
      dailyCapacity: (json['dailyCapacity'] as num?)?.toInt() ?? 4,
      todayWorkloadHours:
          (json['todayWorkloadHours'] as num?)?.toDouble() ?? 0.0,
      todayRemainingHours:
          (json['todayRemainingHours'] as num?)?.toDouble() ?? 8.0,
      overloadedDays: rawOverloaded.map((e) => e.toString()).toList(),
      dailyWorkload: rawDaily
          .whereType<Map<String, dynamic>>()
          .map(DailyWorkloadItem.fromJson)
          .toList(),
      garmentComplexityHours: complexity,
    );
  }
}

/// Customer summary aggregated from orders.
class TailorCustomerSummary {
  const TailorCustomerSummary({
    required this.name,
    required this.phone,
    required this.email,
    required this.savedMeasurements,
    required this.currentBookingStatus,
    required this.previousOrders,
  });

  final String name;
  final String phone;
  final String email;
  final Map<String, String> savedMeasurements;
  final TailorOrderStatus currentBookingStatus;
  final List<TailorOrderModel> previousOrders;

  factory TailorCustomerSummary.fromJson(Map<String, dynamic> json) {
    final measurements = <String, String>{};
    if (json['savedMeasurements'] is Map) {
      (json['savedMeasurements'] as Map).forEach((k, v) {
        measurements[k.toString()] = v.toString();
      });
    }
    final rawOrders = json['previousOrders'] as List? ?? [];
    return TailorCustomerSummary(
      name: (json['name'] ?? 'Customer').toString(),
      phone: (json['phone'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      savedMeasurements: measurements,
      currentBookingStatus: TailorOrderStatus.fromApi(
        json['currentBookingStatus']?.toString(),
      ),
      previousOrders: rawOrders
          .whereType<Map<String, dynamic>>()
          .map(TailorOrderModel.fromJson)
          .toList(),
    );
  }
}

/// Dashboard overview payload from `/api/tailor/dashboard`.
class TailorDashboardOverview {
  const TailorDashboardOverview({
    required this.profile,
    required this.totalOrders,
    required this.pendingRequests,
    required this.ordersInProgress,
    required this.completedOrders,
    required this.todayWorkloadHours,
    required this.dailyWorkingHours,
    required this.monthlyEarningsReceived,
    required this.totalEarningsReceived,
    required this.pendingPayments,
    required this.quotedUnconfirmedAmount,
    required this.orders,
    required this.workload,
    this.isOfflineSample = false,
  });

  final TailorProfileModel profile;
  final int totalOrders;
  final int pendingRequests;
  final int ordersInProgress;
  final int completedOrders;
  final double todayWorkloadHours;
  final double dailyWorkingHours;
  final double monthlyEarningsReceived;
  final double totalEarningsReceived;
  final double pendingPayments;
  final double quotedUnconfirmedAmount;
  final List<TailorOrderModel> orders;
  final WorkloadSummaryModel workload;
  final bool isOfflineSample;

  factory TailorDashboardOverview.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] as Map<String, dynamic>? ?? {};
    final rawOrders = json['orders'] as List? ?? [];
    return TailorDashboardOverview(
      profile: TailorProfileModel.fromJson(
        json['profile'] as Map<String, dynamic>? ?? {},
      ),
      totalOrders: (stats['totalOrders'] as num?)?.toInt() ?? 0,
      pendingRequests: (stats['pendingRequests'] as num?)?.toInt() ?? 0,
      ordersInProgress: (stats['ordersInProgress'] as num?)?.toInt() ?? 0,
      completedOrders: (stats['completedOrders'] as num?)?.toInt() ?? 0,
      todayWorkloadHours:
          (stats['todayWorkloadHours'] as num?)?.toDouble() ?? 0.0,
      dailyWorkingHours:
          (stats['dailyWorkingHours'] as num?)?.toDouble() ?? 8.0,
      monthlyEarningsReceived:
          (stats['monthlyEarningsReceived'] as num?)?.toDouble() ?? 0.0,
      totalEarningsReceived:
          (stats['totalEarningsReceived'] as num?)?.toDouble() ?? 0.0,
      pendingPayments: (stats['pendingPayments'] as num?)?.toDouble() ?? 0.0,
      quotedUnconfirmedAmount:
          (stats['quotedUnconfirmedAmount'] as num?)?.toDouble() ?? 0.0,
      orders: rawOrders
          .whereType<Map<String, dynamic>>()
          .map(TailorOrderModel.fromJson)
          .toList(),
      workload: WorkloadSummaryModel.fromJson(
        json['workload'] as Map<String, dynamic>? ?? {},
      ),
      isOfflineSample: false,
    );
  }
}
