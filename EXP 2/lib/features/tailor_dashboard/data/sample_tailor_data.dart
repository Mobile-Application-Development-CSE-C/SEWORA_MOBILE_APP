import '../../auth/models/user_model.dart';
import '../models/tailor_dashboard_models.dart';

/// Clearly labelled offline sample data used ONLY when the backend server
/// is unreachable and the user chooses to preview the UI offline.
class SampleTailorData {
  SampleTailorData._();

  static const Map<String, double> defaultComplexityHours = {
    'Basic Blouse': 2.0,
    'Kurti': 3.0,
    'Bridal Lehenga/Suit': 10.0,
    'Chudithar Stitching': 3.0,
    'Salwar Stitching': 3.5,
    'Alterations': 1.5,
    'Pant Stitching': 2.5,
  };

  static TailorDashboardOverview offlinePreview(UserModel? user) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final profile = TailorProfileModel(
      id: 'offline_sample',
      tailorName: (user?.fullName.isNotEmpty ?? false)
          ? user!.fullName
          : 'Meera Krishnan',
      shopName: 'Atelier Meera Studio (Offline Sample)',
      shopLocation: 'Indiranagar, Bengaluru',
      contactPhone: (user?.phone.isNotEmpty ?? false)
          ? user!.phone
          : '9845012345',
      contactEmail: (user?.email.isNotEmpty ?? false)
          ? user!.email
          : 'tailor@sewora.app',
      profilePhoto:
          'https://images.unsplash.com/photo-1556905055-8f358a7a47b2?auto=format&fit=crop&w=900&q=80',
      services: const [
        'Blouse Stitching',
        'Chudithar Stitching',
        'Salwar Stitching',
        'Alterations',
        'Custom Dress Design',
        'Pant Stitching',
      ],
      startingPrices: const {
        'Blouse Stitching': 450,
        'Chudithar Stitching': 550,
        'Salwar Stitching': 600,
        'Alterations': 150,
        'Custom Dress Design': 1200,
        'Pant Stitching': 500,
      },
      dailyWorkingHours: 8,
      dailyCapacity: 4,
      isAvailable: true,
      garmentComplexityHours: defaultComplexityHours,
    );

    final orders = [
      TailorOrderModel(
        id: 'sample_1',
        orderCode: 'SEW-3101',
        customerName: 'Ananya Sharma',
        customerPhone: '9845012345',
        customerEmail: 'ananya@example.com',
        customerAvatar: '',
        category: 'Blouse Stitching',
        garmentType: 'Basic Blouse',
        designImage:
            'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=800&q=80',
        measurements: const {
          'Bust': '35.5 in',
          'Waist': '29.0 in',
          'Shoulder': '14.5 in',
          'Length': '14.5 in',
        },
        specialInstructions: 'Boat neck with gold piping and back dori.',
        requestedDeliveryDate: today.add(const Duration(days: 2)),
        estimatedHours: 2.0,
        status: TailorOrderStatus.requestReceived,
        amountQuoted: 0,
        amountReceived: 0,
        paymentStatus: 'unpaid',
      ),
      TailorOrderModel(
        id: 'sample_2',
        orderCode: 'SEW-3102',
        customerName: 'Divya Nair',
        customerPhone: '9880198765',
        customerEmail: 'divya@example.com',
        customerAvatar: '',
        category: 'Custom Dress Design',
        garmentType: 'Bridal Lehenga/Suit',
        designImage:
            'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?auto=format&fit=crop&w=800&q=80',
        measurements: const {
          'Bust': '36.0 in',
          'Waist': '30.0 in',
          'Hip': '39.0 in',
          'Length': '43.0 in',
        },
        specialInstructions: 'Bridal lehenga with heavy flare & can-can.',
        requestedDeliveryDate: today.add(const Duration(days: 4)),
        estimatedHours: 10.0,
        status: TailorOrderStatus.requestReceived,
        amountQuoted: 0,
        amountReceived: 0,
        paymentStatus: 'unpaid',
      ),
      TailorOrderModel(
        id: 'sample_3',
        orderCode: 'SEW-3103',
        customerName: 'Priya Menon',
        customerPhone: '9741122334',
        customerEmail: 'priya@example.com',
        customerAvatar: '',
        category: 'Chudithar Stitching',
        garmentType: 'Kurti',
        designImage:
            'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?auto=format&fit=crop&w=800&q=80',
        measurements: const {
          'Bust': '34.0 in',
          'Waist': '28.5 in',
          'Sleeve': '16.0 in',
          'Length': '41.0 in',
        },
        specialInstructions: 'Cotton lining with side slits.',
        requestedDeliveryDate: today.add(const Duration(days: 1)),
        scheduledDate: today,
        estimatedHours: 3.0,
        quotation: OrderQuotation(
          quotedPrice: 750,
          estimatedDeliveryDate: today,
          additionalInstructions: 'Includes pure cotton lining.',
          customerDecision: 'accepted',
        ),
        status: TailorOrderStatus.stitchingStarted,
        amountQuoted: 750,
        amountReceived: 350,
        paymentStatus: 'partial',
      ),
      TailorOrderModel(
        id: 'sample_4',
        orderCode: 'SEW-3104',
        customerName: 'Sneha Reddy',
        customerPhone: '9900112233',
        customerEmail: 'sneha@example.com',
        customerAvatar: '',
        category: 'Pant Stitching',
        garmentType: 'Kurti',
        designImage:
            'https://images.unsplash.com/photo-1594938298603-c8148c4dae35?auto=format&fit=crop&w=800&q=80',
        measurements: const {
          'Waist': '29.5 in',
          'Hip': '38.0 in',
          'Inseam': '29.0 in',
        },
        specialInstructions: 'High-waist cigarette pants.',
        requestedDeliveryDate: today.subtract(const Duration(days: 1)),
        scheduledDate: today.subtract(const Duration(days: 1)),
        estimatedHours: 3.0,
        quotation: OrderQuotation(
          quotedPrice: 650,
          estimatedDeliveryDate: today.subtract(const Duration(days: 1)),
          customerDecision: 'accepted',
        ),
        status: TailorOrderStatus.completed,
        amountQuoted: 650,
        amountReceived: 650,
        paymentStatus: 'paid',
      ),
    ];

    final todayStr = today.toIso8601String().split('T')[0];

    return TailorDashboardOverview(
      profile: profile,
      totalOrders: orders.length,
      pendingRequests: 2,
      ordersInProgress: 1,
      completedOrders: 1,
      todayWorkloadHours: 3.0,
      dailyWorkingHours: 8.0,
      monthlyEarningsReceived: 1000,
      totalEarningsReceived: 1000,
      pendingPayments: 400,
      quotedUnconfirmedAmount: 0,
      orders: orders,
      workload: WorkloadSummaryModel(
        dailyWorkingHours: 8.0,
        dailyCapacity: 4,
        todayWorkloadHours: 3.0,
        todayRemainingHours: 5.0,
        overloadedDays: const [],
        dailyWorkload: [
          DailyWorkloadItem(
            date: todayStr,
            assignedHours: 3.0,
            remainingHours: 5.0,
            orderCount: 1,
            isOverloaded: false,
            orders: [orders[2]],
          ),
        ],
        garmentComplexityHours: defaultComplexityHours,
      ),
      isOfflineSample: true,
    );
  }
}
