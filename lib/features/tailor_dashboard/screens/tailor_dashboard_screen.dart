import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/sewora_colors.dart';
import '../../../shared/widgets/sewora_button.dart';
import '../../../shared/widgets/sewora_image.dart';
import '../../../shared/widgets/sewora_logo.dart';
import '../../../shared/widgets/sewora_snackbar.dart';
import '../../auth/models/user_model.dart';
import '../../auth/services/secure_storage_service.dart';
import '../data/sample_tailor_data.dart';
import '../models/tailor_dashboard_models.dart';
import '../services/tailor_api_service.dart';
import '../widgets/tailor_stat_card.dart';
import 'quotation_form_sheet.dart';
import 'request_details_screen.dart';
import 'tailor_customers_screen.dart';
import 'tailor_earnings_screen.dart';
import 'workload_management_screen.dart';

/// Complete Tailor Dashboard for SEWORA with 5 IndexedStack tabs and MongoDB API sync.
class TailorDashboardScreen extends StatefulWidget {
  const TailorDashboardScreen({super.key, this.user});

  final UserModel? user;

  @override
  State<TailorDashboardScreen> createState() => _TailorDashboardScreenState();
}

class _TailorDashboardScreenState extends State<TailorDashboardScreen> {
  final TailorApiService _api = TailorApiService();

  int _currentIndex = 0;
  bool _isLoading = true;
  String? _errorMessage;
  TailorDashboardOverview? _overview;

  // Profile form controllers
  final _tailorNameCtrl = TextEditingController();
  final _shopNameCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _photoCtrl = TextEditingController();
  bool _isAvailable = true;
  int _dailyCapacity = 4;
  double _dailyWorkingHours = 8;
  List<String> _selectedServices = [];
  Map<String, double> _startingPrices = {};
  bool _isSavingProfile = false;

  static const List<String> _allServices = [
    'Blouse Stitching',
    'Chudithar Stitching',
    'Salwar Stitching',
    'Alterations',
    'Custom Dress Design',
    'Pant Stitching',
  ];

  static const List<String> _tabTitles = [
    'SEWORA Studio',
    'Booking Requests',
    'Order Management',
    'Stitching Schedule',
    'Studio Profile',
  ];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  @override
  void dispose() {
    _tailorNameCtrl.dispose();
    _shopNameCtrl.dispose();
    _locationCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _photoCtrl.dispose();
    super.dispose();
  }

  void _syncProfileControllers(TailorProfileModel profile) {
    _tailorNameCtrl.text = profile.tailorName;
    _shopNameCtrl.text = profile.shopName;
    _locationCtrl.text = profile.shopLocation;
    _phoneCtrl.text = profile.contactPhone;
    _emailCtrl.text = profile.contactEmail;
    _photoCtrl.text = profile.profilePhoto;
    _isAvailable = profile.isAvailable;
    _dailyCapacity = profile.dailyCapacity;
    _dailyWorkingHours = profile.dailyWorkingHours;
    _selectedServices = List<String>.from(profile.services);
    _startingPrices = Map<String, double>.from(profile.startingPrices);
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _api.fetchDashboard();
      if (!mounted) return;
      _syncProfileControllers(data.profile);
      setState(() {
        _overview = data;
        _isLoading = false;
      });
    } on TailorApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    }
  }

  void _loadOfflineSamplePreview() {
    final sample = SampleTailorData.offlinePreview(widget.user);
    _syncProfileControllers(sample.profile);
    setState(() {
      _overview = sample;
      _errorMessage = null;
      _isLoading = false;
    });
  }

  Future<void> _seedSampleToMongoDb() async {
    try {
      await _api.seedSampleOrders();
      if (!mounted) return;
      SeworaSnackBar.showSuccess(
        context,
        'Sample orders seeded into MongoDB.',
      );
      await _loadDashboard();
    } on TailorApiException catch (e) {
      if (!mounted) return;
      SeworaSnackBar.showError(context, e.message);
    }
  }

  Future<void> _openQuotationSheet(TailorOrderModel order) async {
    final overview = _overview;
    if (overview == null) return;

    final submission = await showModalBottomSheet<QuotationSubmission>(
      context: context,
      isScrollControlled: true,
      backgroundColor: SeworaColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => QuotationFormSheet(
        order: order,
        workload: overview.workload,
      ),
    );

    if (submission == null) return;

    if (overview.isOfflineSample) {
      if (!mounted) return;
      SeworaSnackBar.showError(
        context,
        'Offline sample preview active. Connect backend to persist quotations.',
      );
      return;
    }

    try {
      final result = await _api.sendQuotation(
        orderId: order.id,
        quotedPrice: submission.quotedPrice,
        estimatedDeliveryDate: submission.estimatedDeliveryDate,
        additionalInstructions: submission.additionalInstructions,
      );
      if (!mounted) return;
      SeworaSnackBar.showSuccess(
        context,
        result.workloadWarning != null
            ? '${result.message} (${result.workloadWarning})'
            : result.message,
      );
      await _loadDashboard();
    } on TailorApiException catch (e) {
      if (!mounted) return;
      SeworaSnackBar.showError(context, e.message);
    }
  }

  Future<void> _recordCustomerDecision(
    TailorOrderModel order,
    String decision,
  ) async {
    if (_overview?.isOfflineSample == true) {
      SeworaSnackBar.showError(
        context,
        'Offline sample preview active. Connect backend to update MongoDB.',
      );
      return;
    }
    try {
      await _api.recordCustomerDecision(orderId: order.id, decision: decision);
      if (!mounted) return;
      SeworaSnackBar.showSuccess(
        context,
        decision == 'accepted'
            ? 'Customer accepted quotation! Order confirmed.'
            : 'Customer rejected quotation.',
      );
      await _loadDashboard();
    } on TailorApiException catch (e) {
      if (!mounted) return;
      SeworaSnackBar.showError(context, e.message);
    }
  }

  Future<void> _rejectRequest(TailorOrderModel order) async {
    if (_overview?.isOfflineSample == true) {
      SeworaSnackBar.showError(
        context,
        'Offline sample preview active. Connect backend to update MongoDB.',
      );
      return;
    }
    try {
      await _api.rejectRequest(order.id);
      if (!mounted) return;
      SeworaSnackBar.showSuccess(context, 'Request ${order.orderCode} rejected.');
      await _loadDashboard();
    } on TailorApiException catch (e) {
      if (!mounted) return;
      SeworaSnackBar.showError(context, e.message);
    }
  }

  Future<void> _updateOrderStatus(
    TailorOrderModel order,
    TailorOrderStatus newStatus, {
    double? amountReceived,
  }) async {
    if (_overview?.isOfflineSample == true) {
      SeworaSnackBar.showError(
        context,
        'Offline sample preview active. Connect backend to update MongoDB.',
      );
      return;
    }
    try {
      await _api.updateOrderStatus(
        orderId: order.id,
        status: newStatus,
        amountReceived: amountReceived,
      );
      if (!mounted) return;
      SeworaSnackBar.showSuccess(
        context,
        'Order ${order.orderCode} updated to ${newStatus.label}.',
      );
      await _loadDashboard();
    } on TailorApiException catch (e) {
      if (!mounted) return;
      SeworaSnackBar.showError(context, e.message);
    }
  }

  Future<void> _saveProfile() async {
    final overview = _overview;
    if (overview == null) return;
    if (overview.isOfflineSample) {
      SeworaSnackBar.showError(
        context,
        'Offline sample preview active. Connect backend to save profile.',
      );
      return;
    }

    setState(() => _isSavingProfile = true);
    try {
      final updated = overview.profile.copyWith(
        tailorName: _tailorNameCtrl.text.trim(),
        shopName: _shopNameCtrl.text.trim(),
        shopLocation: _locationCtrl.text.trim(),
        contactPhone: _phoneCtrl.text.trim(),
        contactEmail: _emailCtrl.text.trim(),
        profilePhoto: _photoCtrl.text.trim(),
        services: _selectedServices,
        startingPrices: _startingPrices,
        dailyCapacity: _dailyCapacity,
        dailyWorkingHours: _dailyWorkingHours,
        isAvailable: _isAvailable,
      );
      await _api.updateProfile(updated);
      if (!mounted) return;
      SeworaSnackBar.showSuccess(context, 'Studio profile saved to MongoDB.');
      await _loadDashboard();
    } on TailorApiException catch (e) {
      if (!mounted) return;
      SeworaSnackBar.showError(context, e.message);
    } finally {
      if (mounted) setState(() => _isSavingProfile = false);
    }
  }

  Future<void> _logout() async {
    await SecureStorageService().clearSession();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.landing,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: _currentIndex == 0
            ? const SeworaLogo(iconSize: 32, fontSize: 18)
            : Text(_tabTitles[_currentIndex]),
        actions: [
          IconButton(
            tooltip: 'Tailor Bookings (MongoDB)',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.bookings),
            icon: const Icon(LucideIcons.calendarCheck, size: 19),
          ),
          IconButton(
            tooltip: 'Refresh from Server',
            onPressed: _loadDashboard,
            icon: const Icon(LucideIcons.refreshCw, size: 19),
          ),
          IconButton(
            tooltip: 'Sign Out',
            onPressed: _logout,
            icon: const Icon(LucideIcons.logOut, size: 19),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: SeworaColors.white,
          border: const Border(
            top: BorderSide(color: SeworaColors.borderSoft),
          ),
          boxShadow: [
            BoxShadow(
              color: SeworaColors.textDeepPurple.withValues(alpha: 0.06),
              blurRadius: 18,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: SeworaColors.white,
          selectedItemColor: SeworaColors.primaryCoralPink,
          unselectedItemColor: SeworaColors.textMutedPurple,
          selectedFontSize: 11.5,
          unselectedFontSize: 11,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.layoutDashboard),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.inbox),
              label: 'Requests',
            ),
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.scissors),
              label: 'Orders',
            ),
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.calendarClock),
              label: 'Schedule',
            ),
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.store),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: SeworaColors.primaryCoralPink),
      );
    }

    if (_errorMessage != null && _overview == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: SeworaColors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: SeworaColors.borderSoft),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    LucideIcons.serverOff,
                    size: 40,
                    color: SeworaColors.primaryCoralPink,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Backend Connection Unavailable',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: SeworaColors.textDeepPurple,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: SeworaColors.textMutedPurple,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SeworaGradientButton(
                    label: 'Retry Server Connection',
                    icon: LucideIcons.refreshCw,
                    onPressed: _loadDashboard,
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: _loadOfflineSamplePreview,
                    child: const Text('Preview with Offline Sample Data'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final overview = _overview!;
    return IndexedStack(
      index: _currentIndex,
      children: [
        _buildHomeTab(overview),
        _buildRequestsTab(overview),
        _buildOrdersTab(overview),
        _buildScheduleTab(overview),
        _buildProfileTab(overview),
      ],
    );
  }

  Widget _centered(Widget child) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: child,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 1: HOME OVERVIEW
  // ---------------------------------------------------------------------------
  Widget _buildHomeTab(TailorDashboardOverview overview) {
    final profile = overview.profile;
    final workloadRatio = overview.dailyWorkingHours > 0
        ? overview.todayWorkloadHours / overview.dailyWorkingHours
        : 0.0;

    return _centered(
      SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (overview.isOfflineSample)
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: SeworaColors.warningAmber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: SeworaColors.warningAmber.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      LucideIcons.triangleAlert,
                      size: 18,
                      color: SeworaColors.warningAmber,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Offline Sample Mode — Connect Node.js + MongoDB for live persistence.',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: SeworaColors.textDeepPurple,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _loadDashboard,
                      child: const Text('Reconnect'),
                    ),
                  ],
                ),
              ),
            _buildTailorHeroCard(profile, overview.isOfflineSample),
            if (!overview.isOfflineSample && overview.orders.isEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: SeworaColors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: SeworaColors.borderSoft),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Your MongoDB tailor workspace is ready. Seed sample requests to test quotations, workload, and order status updates.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: SeworaColors.textMutedPurple,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _seedSampleToMongoDb,
                      child: const Text('Seed Orders'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            const Text(
              'Studio Overview',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: SeworaColors.textDeepPurple,
              ),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 820 ? 3 : 2;
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: cols,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: constraints.maxWidth >= 600 ? 1.35 : 1.05,
                  children: [
                    TailorStatCard(
                      title: 'Total Orders',
                      value: '${overview.totalOrders}',
                      subtitle: 'All studio requests & orders',
                      icon: LucideIcons.layers,
                      accentColor: SeworaColors.secondaryLavender,
                      onTap: () => setState(() => _currentIndex = 2),
                    ),
                    TailorStatCard(
                      title: 'Pending Requests',
                      value: '${overview.pendingRequests}',
                      subtitle: 'Awaiting quote or confirmation',
                      icon: LucideIcons.inbox,
                      accentColor: SeworaColors.warningAmber,
                      onTap: () => setState(() => _currentIndex = 1),
                    ),
                    TailorStatCard(
                      title: 'Orders in Progress',
                      value: '${overview.ordersInProgress}',
                      subtitle: 'Active stitching queue',
                      icon: LucideIcons.scissors,
                      accentColor: SeworaColors.primaryCoralPink,
                      onTap: () => setState(() => _currentIndex = 2),
                    ),
                    TailorStatCard(
                      title: 'Completed Orders',
                      value: '${overview.completedOrders}',
                      subtitle: 'Finished & delivered',
                      icon: LucideIcons.circleCheck,
                      accentColor: SeworaColors.successGreen,
                      onTap: () => setState(() => _currentIndex = 2),
                    ),
                    TailorStatCard(
                      title: "Today's Workload",
                      value:
                          '${overview.todayWorkloadHours.toStringAsFixed(1)}h / ${overview.dailyWorkingHours.toStringAsFixed(0)}h',
                      subtitle: workloadRatio > 1
                          ? 'Overloaded today!'
                          : 'Remaining: ${overview.workload.todayRemainingHours.toStringAsFixed(1)}h',
                      icon: LucideIcons.gauge,
                      accentColor: SeworaColors.primaryCoralDark,
                      progress: workloadRatio,
                      onTap: () => _openWorkloadScreen(overview),
                    ),
                    TailorStatCard(
                      title: 'Monthly Earnings',
                      value: TailorFormatters.inr(
                        overview.monthlyEarningsReceived,
                      ),
                      subtitle:
                          'Pending: ${TailorFormatters.inr(overview.pendingPayments)}',
                      icon: LucideIcons.indianRupee,
                      accentColor: SeworaColors.successGreen,
                      onTap: () => _openEarningsScreen(overview),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 22),
            const Text(
              'Management Modules',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: SeworaColors.textDeepPurple,
              ),
            ),
            const SizedBox(height: 12),
            _ModuleActionTile(
              icon: LucideIcons.gauge,
              color: SeworaColors.primaryCoralPink,
              title: 'Workload & Capacity Management',
              subtitle:
                  'Configure daily hours, garment complexity (2h/3h/10h), and inspect overloaded days.',
              onTap: () => _openWorkloadScreen(overview),
            ),
            const SizedBox(height: 10),
            _ModuleActionTile(
              icon: LucideIcons.users,
              color: SeworaColors.secondaryLavender,
              title: 'Customer Directory & Measurements',
              subtitle:
                  'View customer contact details, saved measurements, and past stitching orders.',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TailorCustomersScreen(
                      orders: overview.orders,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            _ModuleActionTile(
              icon: LucideIcons.wallet,
              color: SeworaColors.successGreen,
              title: 'Earnings & Payment Tracker',
              subtitle:
                  'Track received payments vs pending dues and unconfirmed quotations.',
              onTap: () => _openEarningsScreen(overview),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTailorHeroCard(
    TailorProfileModel profile,
    bool isOfflineSample,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: SeworaColors.brandGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: SeworaColors.primaryCoralPink.withValues(alpha: 0.24),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          SeworaImage(
            imageUrl: profile.profilePhoto,
            width: 72,
            height: 72,
            borderRadius: 20,
            fallbackLabel: profile.shopName,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: SeworaColors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        profile.isAvailable
                            ? 'Accepting Orders'
                            : 'Studio Paused',
                        style: const TextStyle(
                          color: SeworaColors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: SeworaColors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isOfflineSample ? 'Sample' : 'MongoDB Live',
                        style: const TextStyle(
                          color: SeworaColors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Welcome, ${profile.tailorName}',
                  style: const TextStyle(
                    color: SeworaColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${profile.shopName} • ${profile.shopLocation}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: SeworaColors.white.withValues(alpha: 0.9),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openWorkloadScreen(TailorDashboardOverview overview) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WorkloadManagementScreen(
          profile: overview.profile,
          workload: overview.workload,
          onSaveCapacity: (hours, capacity, complexity) async {
            if (overview.isOfflineSample) {
              SeworaSnackBar.showError(
                context,
                'Offline sample preview active. Connect backend to save.',
              );
              return;
            }
            await _api.updateProfile(
              overview.profile.copyWith(
                dailyWorkingHours: hours,
                dailyCapacity: capacity,
                garmentComplexityHours: complexity,
              ),
            );
            if (!mounted) return;
            SeworaSnackBar.showSuccess(
              context,
              'Workload capacity settings saved.',
            );
            await _loadDashboard();
          },
        ),
      ),
    );
  }

  void _openEarningsScreen(TailorDashboardOverview overview) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TailorEarningsScreen(overview: overview),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 2: NEW BOOKING REQUESTS
  // ---------------------------------------------------------------------------
  Widget _buildRequestsTab(TailorDashboardOverview overview) {
    final requests =
        overview.orders.where((o) => o.status.isRequestTab).toList();

    return _centered(
      requests.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.inbox,
                      size: 42,
                      color: SeworaColors.secondaryLavender,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No Pending Booking Requests',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: SeworaColors.textDeepPurple,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'New customer stitching requests will appear here for quotation.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: SeworaColors.textMutedPurple,
                      ),
                    ),
                    if (!overview.isOfflineSample &&
                        overview.orders.isEmpty) ...[
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _seedSampleToMongoDb,
                        child: const Text('Seed Sample Requests'),
                      ),
                    ],
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(18),
              itemCount: requests.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final req = requests[index];
                return _RequestCard(
                  order: req,
                  onViewDetails: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => RequestDetailsScreen(
                          order: req,
                          onAcceptAndQuote: () => _openQuotationSheet(req),
                          onReject: () => _rejectRequest(req),
                        ),
                      ),
                    );
                  },
                  onAccept: () => _openQuotationSheet(req),
                  onReject: () => _rejectRequest(req),
                  onSimulateCustomerDecision: (decision) =>
                      _recordCustomerDecision(req, decision),
                );
              },
            ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 3: ORDER MANAGEMENT
  // ---------------------------------------------------------------------------
  Widget _buildOrdersTab(TailorDashboardOverview overview) {
    final orders = overview.orders
        .where((o) => o.status != TailorOrderStatus.rejected)
        .toList();

    return _centered(
      orders.isEmpty
          ? const Center(
              child: Text(
                'No orders found.',
                style: TextStyle(color: SeworaColors.textMutedPurple),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(18),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final order = orders[index];
                return _OrderManagementCard(
                  order: order,
                  onStatusSelected: (newStatus) =>
                      _updateOrderStatus(order, newStatus),
                  onMarkPaid: () => _updateOrderStatus(
                    order,
                    order.status,
                    amountReceived: order.amountQuoted,
                  ),
                );
              },
            ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 4: SCHEDULE
  // ---------------------------------------------------------------------------
  Widget _buildScheduleTab(TailorDashboardOverview overview) {
    final activeOrders = overview.orders
        .where((o) => o.status.isActiveOrder)
        .toList()
      ..sort(
        (a, b) => a.effectiveDeliveryDate.compareTo(b.effectiveDeliveryDate),
      );

    final overdue = activeOrders.where((o) => o.isOverdue).toList();
    final urgent = activeOrders.where((o) => o.isUrgent).toList();

    return _centered(
      SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 136,
                    child: TailorStatCard(
                      title: 'Overdue Orders',
                      value: '${overdue.length}',
                      subtitle: 'Past delivery date',
                      icon: LucideIcons.triangleAlert,
                      accentColor: SeworaColors.errorRed,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 136,
                    child: TailorStatCard(
                      title: 'Urgent (48h)',
                      value: '${urgent.length}',
                      subtitle: 'Due within 2 days',
                      icon: LucideIcons.flame,
                      accentColor: SeworaColors.warningAmber,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Upcoming Delivery Schedule',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: SeworaColors.textDeepPurple,
              ),
            ),
            const SizedBox(height: 10),
            if (activeOrders.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: SeworaColors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: SeworaColors.borderSoft),
                ),
                child: const Text(
                  'No confirmed orders in your schedule yet.',
                  style: TextStyle(color: SeworaColors.textMutedPurple),
                ),
              )
            else
              ...activeOrders.map((order) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: SeworaColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: order.isOverdue
                          ? SeworaColors.errorRed
                          : order.isUrgent
                              ? SeworaColors.warningAmber
                              : SeworaColors.borderSoft,
                    ),
                  ),
                  child: Row(
                    children: [
                      SeworaImage(
                        imageUrl: order.designImage,
                        width: 54,
                        height: 54,
                        borderRadius: 12,
                        fallbackLabel: order.category,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${order.orderCode} • ${order.customerName}',
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: SeworaColors.textDeepPurple,
                              ),
                            ),
                            Text(
                              '${order.category} (${order.estimatedHours}h) • ${order.status.label}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: SeworaColors.textMutedPurple,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            TailorFormatters.shortDate(
                              order.effectiveDeliveryDate,
                            ),
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: order.isOverdue
                                  ? SeworaColors.errorRed
                                  : SeworaColors.textDeepPurple,
                            ),
                          ),
                          if (order.isOverdue || order.isUrgent)
                            Text(
                              order.isOverdue ? 'OVERDUE' : 'URGENT',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: order.isOverdue
                                    ? SeworaColors.errorRed
                                    : SeworaColors.warningAmber,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 5: TAILOR PROFILE
  // ---------------------------------------------------------------------------
  Widget _buildProfileTab(TailorDashboardOverview overview) {
    return _centered(
      SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: SeworaColors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: SeworaColors.borderSoft),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SeworaImage(
                    imageUrl: _photoCtrl.text.trim(),
                    width: 68,
                    height: 68,
                    borderRadius: 18,
                    fallbackLabel: _shopNameCtrl.text,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Studio Availability',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      subtitle: Text(
                        _isAvailable
                            ? 'Open for new customer requests'
                            : 'Temporarily paused',
                        style: const TextStyle(fontSize: 12),
                      ),
                      activeTrackColor: SeworaColors.primaryCoralPink,
                      value: _isAvailable,
                      onChanged: (v) => setState(() => _isAvailable = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _tailorNameCtrl,
                decoration: const InputDecoration(labelText: 'Tailor Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _shopNameCtrl,
                decoration: const InputDecoration(labelText: 'Shop Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _locationCtrl,
                decoration: const InputDecoration(labelText: 'Shop Location'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _phoneCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Contact Phone'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _emailCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Contact Email'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _photoCtrl,
                decoration:
                    const InputDecoration(labelText: 'Profile Photo URL'),
              ),
              const SizedBox(height: 18),
              const Text(
                'Stitching Services Offered',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: SeworaColors.textDeepPurple,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _allServices.map((service) {
                  final selected = _selectedServices.contains(service);
                  return FilterChip(
                    label: Text(service),
                    selected: selected,
                    selectedColor:
                        SeworaColors.primaryCoralPink.withValues(alpha: 0.16),
                    onSelected: (value) {
                      setState(() {
                        if (value) {
                          _selectedServices.add(service);
                        } else {
                          _selectedServices.remove(service);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              const Text(
                'Starting Prices (₹)',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: SeworaColors.textDeepPurple,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _selectedServices.map((service) {
                  final price = _startingPrices[service] ?? 450;
                  return ActionChip(
                    label: Text('$service: ₹${price.toStringAsFixed(0)}'),
                    onPressed: () async {
                      final ctrl = TextEditingController(
                        text: price.toStringAsFixed(0),
                      );
                      final updated = await showDialog<double>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text('Starting Price: $service'),
                          content: TextField(
                            controller: ctrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Price (₹)',
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(
                                ctx,
                                double.tryParse(ctrl.text.trim()),
                              ),
                              child: const Text('Update'),
                            ),
                          ],
                        ),
                      );
                      if (updated != null && updated > 0) {
                        setState(() => _startingPrices[service] = updated);
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              SeworaGradientButton(
                label: _isSavingProfile ? 'Saving...' : 'Save Studio Profile',
                isLoading: _isSavingProfile,
                icon: LucideIcons.save,
                onPressed: _saveProfile,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(LucideIcons.logOut, size: 18),
                  label: const Text('Sign Out'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleActionTile extends StatelessWidget {
  const _ModuleActionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: SeworaColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: SeworaColors.borderSoft),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 22),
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
                        fontWeight: FontWeight.w700,
                        color: SeworaColors.textDeepPurple,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: SeworaColors.textMutedPurple,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: SeworaColors.textMutedPurple,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.order,
    required this.onViewDetails,
    required this.onAccept,
    required this.onReject,
    required this.onSimulateCustomerDecision,
  });

  final TailorOrderModel order;
  final VoidCallback onViewDetails;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final ValueChanged<String> onSimulateCustomerDecision;

  @override
  Widget build(BuildContext context) {
    final isQuoted = order.status == TailorOrderStatus.quoted;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SeworaColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: SeworaColors.borderSoft),
        boxShadow: [
          BoxShadow(
            color: SeworaColors.textDeepPurple.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SeworaImage(
                imageUrl: order.designImage,
                width: 84,
                height: 92,
                borderRadius: 14,
                fallbackLabel: order.category,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            order.customerName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: SeworaColors.textDeepPurple,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: order.status.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            order.status.label,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: order.status.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${order.category} (${order.garmentType} • ${order.estimatedHours}h)',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: SeworaColors.primaryCoralPink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Requested Delivery: ${TailorFormatters.shortDate(order.requestedDeliveryDate)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: SeworaColors.textMutedPurple,
                      ),
                    ),
                    if (order.specialInstructions.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        order.specialInstructions,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: SeworaColors.textDeepPurple,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (order.measurements.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: order.measurements.entries.take(4).map((e) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: SeworaColors.backgroundCream,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${e.key}: ${e.value}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          if (isQuoted && order.quotation != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: SeworaColors.warningAmber.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quoted ${TailorFormatters.inr(order.quotation!.quotedPrice ?? 0)} • '
                    'Awaiting Customer Acceptance',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: SeworaColors.textDeepPurple,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () =>
                              onSimulateCustomerDecision('rejected'),
                          child: const Text('Customer Rejects'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () =>
                              onSimulateCustomerDecision('accepted'),
                          child: const Text('Customer Accepts'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onViewDetails,
                    child: const Text('View Details'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: SeworaColors.errorRed,
                      side: const BorderSide(color: SeworaColors.errorRed),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onAccept,
                    child: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _OrderManagementCard extends StatelessWidget {
  const _OrderManagementCard({
    required this.order,
    required this.onStatusSelected,
    required this.onMarkPaid,
  });

  final TailorOrderModel order;
  final ValueChanged<TailorOrderStatus> onStatusSelected;
  final VoidCallback onMarkPaid;

  static const List<TailorOrderStatus> _workflowSteps = [
    TailorOrderStatus.requestReceived,
    TailorOrderStatus.accepted,
    TailorOrderStatus.stitchingStarted,
    TailorOrderStatus.readyForDelivery,
    TailorOrderStatus.completed,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SeworaColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: SeworaColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SeworaImage(
                imageUrl: order.designImage,
                width: 68,
                height: 74,
                borderRadius: 14,
                fallbackLabel: order.category,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${order.orderCode} • ${order.customerName}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: SeworaColors.textDeepPurple,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: order.status.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            order.status.label,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: order.status.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${order.category} • Due: ${TailorFormatters.shortDate(order.effectiveDeliveryDate)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: SeworaColors.textMutedPurple,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Price: ${TailorFormatters.inr(order.amountQuoted)} • '
                      'Received: ${TailorFormatters.inr(order.amountReceived)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: SeworaColors.primaryCoralPink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(_workflowSteps.length, (i) {
              final active = order.status.progressStep >= i;
              return Expanded(
                child: Container(
                  height: 6,
                  margin: EdgeInsets.only(right: i < 4 ? 5 : 0),
                  decoration: BoxDecoration(
                    color: active
                        ? SeworaColors.primaryCoralPink
                        : SeworaColors.borderSoft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._workflowSteps.map((step) {
                final isCurrent = order.status == step;
                return ChoiceChip(
                  label: Text(
                    step.label,
                    style: const TextStyle(fontSize: 11),
                  ),
                  selected: isCurrent,
                  selectedColor:
                      SeworaColors.primaryCoralPink.withValues(alpha: 0.16),
                  onSelected: (_) => onStatusSelected(step),
                );
              }),
              if (order.amountQuoted > order.amountReceived)
                ActionChip(
                  avatar: const Icon(
                    LucideIcons.check,
                    size: 14,
                    color: SeworaColors.successGreen,
                  ),
                  label: const Text(
                    'Mark Paid',
                    style: TextStyle(fontSize: 11),
                  ),
                  onPressed: onMarkPaid,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
