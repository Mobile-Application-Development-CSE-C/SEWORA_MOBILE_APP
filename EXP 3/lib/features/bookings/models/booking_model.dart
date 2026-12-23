/// Model representing a Tailor Booking stored in MongoDB (`bookings` collection).
class BookingModel {
  const BookingModel({
    this.id,
    required this.customerName,
    required this.phoneNumber,
    required this.dressType,
    required this.designDescription,
    required this.bookingDate,
    required this.deliveryDate,
    required this.estimatedAmount,
    this.bookingStatus = 'Pending',
  });

  final String? id;
  final String customerName;
  final String phoneNumber;
  final String dressType;
  final String designDescription;
  final DateTime bookingDate;
  final DateTime deliveryDate;
  final double estimatedAmount;
  final String bookingStatus;

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['_id']?.toString(),
      customerName: (json['customerName'] ?? '').toString(),
      phoneNumber: (json['phoneNumber'] ?? '').toString(),
      dressType: (json['dressType'] ?? '').toString(),
      designDescription: (json['designDescription'] ?? '').toString(),
      bookingDate: DateTime.tryParse((json['bookingDate'] ?? '').toString()) ??
          DateTime.now(),
      deliveryDate: DateTime.tryParse((json['deliveryDate'] ?? '').toString()) ??
          DateTime.now().add(const Duration(days: 5)),
      estimatedAmount: (json['estimatedAmount'] is num)
          ? (json['estimatedAmount'] as num).toDouble()
          : double.tryParse((json['estimatedAmount'] ?? '0').toString()) ?? 0,
      bookingStatus: (json['bookingStatus'] ?? 'Pending').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerName': customerName,
      'phoneNumber': phoneNumber,
      'dressType': dressType,
      'designDescription': designDescription,
      'bookingDate': bookingDate.toIso8601String(),
      'deliveryDate': deliveryDate.toIso8601String(),
      'estimatedAmount': estimatedAmount,
      'bookingStatus': bookingStatus,
    };
  }
}
