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
import '../data/sample_customer_data.dart';
import '../models/customer_dashboard_models.dart';
import '../widgets/service_category_card.dart';
import '../widgets/sewora_empty_state.dart';
import '../widgets/tailor_card.dart';
import 'tailor_details_screen.dart';

/// Main Customer Dashboard for SEWORA with 5 IndexedStack sections.
class CustomerDashboardScreen extends StatefulWidget {
  const CustomerDashboardScreen({super.key, this.user});

  final UserModel? user;

  @override
  State<CustomerDashboardScreen> createState() =>
      _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  int _currentIndex = 0;
  String _searchQuery = '';
  String? _selectedService;
  String _bookingFilter = 'All';

  final TextEditingController _homeSearchController = TextEditingController();
  final TextEditingController _exploreSearchController =
      TextEditingController();

  late List<CustomerBooking> _bookings;
  late List<MeasurementProfile> _measurements;

  static const List<String> _tabTitles = [
    'SEWORA',
    'Explore Tailors',
    'My Bookings',
    'Measurements',
    'Profile',
  ];

  @override
  void initState() {
    super.initState();
    _bookings = List<CustomerBooking>.from(SampleCustomerData.initialBookings);
    _measurements = List<MeasurementProfile>.from(
      SampleCustomerData.initialMeasurements,
    );
  }

  @override
  void dispose() {
    _homeSearchController.dispose();
    _exploreSearchController.dispose();
    super.dispose();
  }

  String get _customerFirstName {
    final full = widget.user?.fullName.trim() ?? '';
    if (full.isEmpty) return 'Fashionista';
    return full.split(RegExp(r'\s+')).first;
  }

  List<TailorShop> get _filteredTailors {
    final query = _searchQuery.trim().toLowerCase();
    return SampleCustomerData.nearbyTailors.where((tailor) {
      final matchesName = query.isEmpty ||
          tailor.shopName.toLowerCase().contains(query) ||
          tailor.ownerName.toLowerCase().contains(query);
      final matchesService = _selectedService == null ||
          tailor.services.any(
            (s) => s.toLowerCase() == _selectedService!.toLowerCase(),
          );
      return matchesName && matchesService;
    }).toList();
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
      if (_homeSearchController.text != value) {
        _homeSearchController.value = TextEditingValue(
          text: value,
          selection: TextSelection.collapsed(offset: value.length),
        );
      }
      if (_exploreSearchController.text != value) {
        _exploreSearchController.value = TextEditingValue(
          text: value,
          selection: TextSelection.collapsed(offset: value.length),
        );
      }
    });
  }

  void _toggleServiceFilter(String serviceName) {
    setState(() {
      _selectedService = _selectedService == serviceName ? null : serviceName;
    });
  }

  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _selectedService = null;
      _homeSearchController.clear();
      _exploreSearchController.clear();
    });
  }

  Future<void> _openTailorDetails(TailorShop tailor) async {
    final newBooking = await Navigator.of(context).push<CustomerBooking>(
      MaterialPageRoute<CustomerBooking>(
        builder: (_) => TailorDetailsScreen(tailor: tailor),
      ),
    );
    if (newBooking != null && mounted) {
      setState(() {
        _bookings.insert(0, newBooking);
        _currentIndex = 2; // Switch to My Bookings
      });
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

  void _addSampleMeasurement() {
    setState(() {
      _measurements.insert(
        0,
        MeasurementProfile(
          id: 'm_${DateTime.now().millisecondsSinceEpoch}',
          profileName: 'Festive Anarkali Fit',
          garmentType: 'Custom Dress Design',
          updatedAt: 'Added just now (Sample)',
          accentColor: SeworaColors.secondaryLavender,
          measurements: const {
            'Bust': '35.5 in',
            'Waist': '29.0 in',
            'Shoulder': '14.5 in',
            'Flare Length': '52.0 in',
          },
          notes: 'Sample measurement profile added locally.',
        ),
      );
    });
    SeworaSnackBar.showSuccess(
      context,
      'Sample measurement profile added.',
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
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: SeworaColors.secondaryLavender.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  LucideIcons.sparkles,
                  size: 13,
                  color: SeworaColors.secondaryLavender,
                ),
                SizedBox(width: 4),
                Text(
                  'Sample UI',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: SeworaColors.textDeepPurple,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: 'Sign Out',
            onPressed: _logout,
            icon: const Icon(LucideIcons.logOut, size: 20),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHomeTab(),
          _buildExploreTab(),
          _buildBookingsTab(),
          _buildMeasurementsTab(),
          _buildProfileTab(),
        ],
      ),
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
              icon: Icon(LucideIcons.house),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.compass),
              label: 'Explore',
            ),
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.calendarCheck),
              label: 'My Bookings',
            ),
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.ruler),
              label: 'Measurements',
            ),
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.user),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenteredBody(Widget child) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: child,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 1: HOME
  // ---------------------------------------------------------------------------
  Widget _buildHomeTab() {
    final upcomingBookings =
        _bookings.where((b) => b.status.isUpcoming).toList();
    final recentOrder = _bookings.isNotEmpty ? _bookings.first : null;
    final filteredTailors = _filteredTailors;

    return _buildCenteredBody(
      SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeBanner(),
            const SizedBox(height: 18),
            _buildSearchField(
              controller: _homeSearchController,
              hintText: 'Search nearby tailors by shop or master name...',
            ),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 720;
                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildUpcomingSummaryCard(upcomingBookings),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _buildRecentOrderStatusCard(recentOrder),
                      ),
                    ],
                  );
                }
                return Column(
                  children: [
                    _buildUpcomingSummaryCard(upcomingBookings),
                    const SizedBox(height: 14),
                    _buildRecentOrderStatusCard(recentOrder),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Stitching Services',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: SeworaColors.textDeepPurple,
                  ),
                ),
                if (_selectedService != null)
                  TextButton(
                    onPressed: _clearFilters,
                    child: const Text('Show All'),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = constraints.maxWidth >= 860
                    ? 3
                    : constraints.maxWidth >= 520
                        ? 3
                        : 2;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: SampleCustomerData.categories.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: constraints.maxWidth >= 600 ? 1.25 : 1.05,
                  ),
                  itemBuilder: (context, index) {
                    final category = SampleCustomerData.categories[index];
                    return ServiceCategoryCard(
                      category: category,
                      isSelected: _selectedService == category.name,
                      onTap: () => _toggleServiceFilter(category.name),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    _selectedService == null
                        ? 'Nearby Tailors (${filteredTailors.length})'
                        : '$_selectedService Tailors (${filteredTailors.length})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: SeworaColors.textDeepPurple,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _currentIndex = 1),
                  child: const Text('Explore All'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (filteredTailors.isEmpty)
              SeworaEmptyState(
                icon: LucideIcons.searchX,
                title: 'No matching tailors found',
                subtitle:
                    'Try clearing your search or selecting another stitching service.',
                actionLabel: 'Reset Filters',
                onAction: _clearFilters,
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredTailors.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final tailor = filteredTailors[index];
                  return TailorCard(
                    tailor: tailor,
                    onTap: () => _openTailorDetails(tailor),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: SeworaColors.brandGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: SeworaColors.primaryCoralPink.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: -12,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: SeworaColors.white.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: SeworaColors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Your Style, Our Stitch',
                        style: TextStyle(
                          color: SeworaColors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Hello, $_customerFirstName!',
                      style: const TextStyle(
                        color: SeworaColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Discover verified boutique tailors, track stitch progress, and manage your fit passport.',
                      style: TextStyle(
                        color: SeworaColors.white.withValues(alpha: 0.92),
                        fontSize: 13,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: SeworaColors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  LucideIcons.scissors,
                  color: SeworaColors.white,
                  size: 30,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField({
    required TextEditingController controller,
    required String hintText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: SeworaColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: SeworaColors.textDeepPurple.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: _onSearchChanged,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: const Icon(
            LucideIcons.search,
            size: 19,
            color: SeworaColors.primaryCoralPink,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  tooltip: 'Clear search',
                  onPressed: () => _onSearchChanged(''),
                  icon: const Icon(LucideIcons.x, size: 18),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildUpcomingSummaryCard(List<CustomerBooking> upcomingBookings) {
    final nextBooking =
        upcomingBookings.isNotEmpty ? upcomingBookings.first : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SeworaColors.white,
        borderRadius: BorderRadius.circular(20),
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
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: SeworaColors.primaryCoralPink.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  LucideIcons.calendarClock,
                  size: 18,
                  color: SeworaColors.primaryCoralPink,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Upcoming Booking Summary',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: SeworaColors.textDeepPurple,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _currentIndex = 2),
                child: const Text('View'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (nextBooking == null)
            const Text(
              'No upcoming bookings scheduled. Explore tailors to book a sample slot.',
              style: TextStyle(
                fontSize: 12.5,
                color: SeworaColors.textMutedPurple,
              ),
            )
          else
            Row(
              children: [
                SeworaImage(
                  imageUrl: nextBooking.imageUrl,
                  width: 56,
                  height: 56,
                  borderRadius: 12,
                  fallbackLabel: nextBooking.serviceName,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nextBooking.serviceName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: SeworaColors.textDeepPurple,
                        ),
                      ),
                      Text(
                        '${nextBooking.shopName} • ${nextBooking.deliveryDate}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: SeworaColors.textMutedPurple,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${upcomingBookings.length} active booking(s) • Sample',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: SeworaColors.primaryCoralPink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildRecentOrderStatusCard(CustomerBooking? recentOrder) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SeworaColors.white,
        borderRadius: BorderRadius.circular(20),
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
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: SeworaColors.secondaryLavender.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  LucideIcons.packageCheck,
                  size: 18,
                  color: SeworaColors.secondaryLavender,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Recent Order Status',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: SeworaColors.textDeepPurple,
                  ),
                ),
              ),
              if (recentOrder != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: recentOrder.status.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    recentOrder.status.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: recentOrder.status.color,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (recentOrder == null)
            const Text(
              'No recent stitching orders to track yet.',
              style: TextStyle(
                fontSize: 12.5,
                color: SeworaColors.textMutedPurple,
              ),
            )
          else ...[
            Text(
              'Order ${recentOrder.id} • ${recentOrder.serviceName}',
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: SeworaColors.textDeepPurple,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: List.generate(4, (step) {
                final completed = step <= recentOrder.status.stepIndex;
                return Expanded(
                  child: Container(
                    height: 6,
                    margin: EdgeInsets.only(right: step < 3 ? 6 : 0),
                    decoration: BoxDecoration(
                      color: completed
                          ? SeworaColors.primaryCoralPink
                          : SeworaColors.borderSoft,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Confirmed',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: SeworaColors.textMutedPurple,
                  ),
                ),
                Text(
                  'Stitching',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: SeworaColors.textMutedPurple,
                  ),
                ),
                Text(
                  'Trial',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: SeworaColors.textMutedPurple,
                  ),
                ),
                Text(
                  'Delivered',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: SeworaColors.textMutedPurple,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 2: EXPLORE
  // ---------------------------------------------------------------------------
  Widget _buildExploreTab() {
    final filteredTailors = _filteredTailors;

    return _buildCenteredBody(
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSearchField(
              controller: _exploreSearchController,
              hintText: 'Filter tailors by shop name or tailor name...',
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All Services'),
                      selected: _selectedService == null,
                      onSelected: (_) => setState(() => _selectedService = null),
                      selectedColor:
                          SeworaColors.primaryCoralPink.withValues(alpha: 0.16),
                    ),
                  ),
                  ...SampleCustomerData.categories.map((category) {
                    final selected = _selectedService == category.name;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category.name),
                        selected: selected,
                        onSelected: (_) => _toggleServiceFilter(category.name),
                        selectedColor: SeworaColors.primaryCoralPink
                            .withValues(alpha: 0.16),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: filteredTailors.isEmpty
                  ? SingleChildScrollView(
                      child: SeworaEmptyState(
                        icon: LucideIcons.searchX,
                        title: 'No Tailors Match Your Filter',
                        subtitle:
                            'No studios matched "$_searchQuery" under ${_selectedService ?? "All Services"}.',
                        actionLabel: 'Reset Search & Filters',
                        onAction: _clearFilters,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: filteredTailors.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final tailor = filteredTailors[index];
                        return TailorCard(
                          tailor: tailor,
                          onTap: () => _openTailorDetails(tailor),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 3: MY BOOKINGS
  // ---------------------------------------------------------------------------
  Widget _buildBookingsTab() {
    final visibleBookings = _bookings.where((booking) {
      if (_bookingFilter == 'Upcoming') return booking.status.isUpcoming;
      if (_bookingFilter == 'Delivered') return !booking.status.isUpcoming;
      return true;
    }).toList();

    return _buildCenteredBody(
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', 'Upcoming', 'Delivered'].map((filter) {
                        final selected = _bookingFilter == filter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(filter),
                            selected: selected,
                            onSelected: (_) =>
                                setState(() => _bookingFilter = filter),
                            selectedColor: SeworaColors.primaryCoralPink
                                .withValues(alpha: 0.16),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      if (_bookings.isEmpty) {
                        _bookings = List<CustomerBooking>.from(
                          SampleCustomerData.initialBookings,
                        );
                      } else {
                        _bookings.clear();
                      }
                    });
                  },
                  child: Text(
                    _bookings.isEmpty ? 'Restore Sample' : 'Clear All',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: visibleBookings.isEmpty
                  ? SingleChildScrollView(
                      child: SeworaEmptyState(
                        icon: LucideIcons.calendarX,
                        title: 'No Bookings Found',
                        subtitle:
                            'You have no bookings in this view right now. Explore nearby tailors or restore sample bookings.',
                        actionLabel: _bookings.isEmpty
                            ? 'Restore Sample Bookings'
                            : 'Explore Tailors',
                        onAction: () {
                          if (_bookings.isEmpty) {
                            setState(() {
                              _bookings = List<CustomerBooking>.from(
                                SampleCustomerData.initialBookings,
                              );
                            });
                          } else {
                            setState(() => _currentIndex = 1);
                          }
                        },
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: visibleBookings.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final booking = visibleBookings[index];
                        return _BookingCard(booking: booking);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 4: MEASUREMENTS
  // ---------------------------------------------------------------------------
  Widget _buildMeasurementsTab() {
    return _buildCenteredBody(
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Saved Measurement Passport (Sample)',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: SeworaColors.textMutedPurple,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _addSampleMeasurement,
                  icon: const Icon(LucideIcons.plus, size: 16),
                  label: const Text('Add Sample'),
                ),
                if (_measurements.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(() => _measurements.clear()),
                    child: const Text('Clear'),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _measurements.isEmpty
                  ? SingleChildScrollView(
                      child: SeworaEmptyState(
                        icon: LucideIcons.ruler,
                        title: 'No Measurements Saved',
                        subtitle:
                            'Add a measurement profile or restore sample measurements to share exact fit details with tailors.',
                        actionLabel: 'Restore Sample Measurements',
                        onAction: () {
                          setState(() {
                            _measurements = List<MeasurementProfile>.from(
                              SampleCustomerData.initialMeasurements,
                            );
                          });
                        },
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: _measurements.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final profile = _measurements[index];
                        return _MeasurementCard(profile: profile);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 5: PROFILE
  // ---------------------------------------------------------------------------
  Widget _buildProfileTab() {
    final user = widget.user;
    final displayName =
        (user?.fullName.isNotEmpty ?? false) ? user!.fullName : 'Demo Customer';
    final displayEmail = (user?.email.isNotEmpty ?? false)
        ? user!.email
        : 'customer@sewora.app';
    final displayPhone =
        (user?.phone.isNotEmpty ?? false) ? user!.phone : '+91 98765 43210';

    return _buildCenteredBody(
      SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: SeworaColors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: SeworaColors.borderSoft),
                boxShadow: [
                  BoxShadow(
                    color: SeworaColors.textDeepPurple.withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      gradient: SeworaColors.brandGradient,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        displayName[0].toUpperCase(),
                        style: const TextStyle(
                          color: SeworaColors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    displayName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: SeworaColors.textDeepPurple,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    displayEmail,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: SeworaColors.textMutedPurple,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    displayPhone,
                    style: const TextStyle(
                      fontSize: 13,
                      color: SeworaColors.textMutedPurple,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _ProfileMetric(
                          value: '${_bookings.length}',
                          label: 'Bookings',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ProfileMetric(
                          value: '${_measurements.length}',
                          label: 'Fit Profiles',
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: _ProfileMetric(
                          value: '5',
                          label: 'Nearby Studios',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: SeworaColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: SeworaColors.borderSoft),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      LucideIcons.calendarCheck,
                      color: SeworaColors.primaryCoralPink,
                    ),
                    title: const Text('My Stitching Bookings'),
                    trailing: const Icon(LucideIcons.chevronRight, size: 18),
                    onTap: () => setState(() => _currentIndex = 2),
                  ),
                  const Divider(height: 1, color: SeworaColors.borderSoft),
                  ListTile(
                    leading: const Icon(
                      LucideIcons.ruler,
                      color: SeworaColors.secondaryLavender,
                    ),
                    title: const Text('Measurement Passport'),
                    trailing: const Icon(LucideIcons.chevronRight, size: 18),
                    onTap: () => setState(() => _currentIndex = 3),
                  ),
                  const Divider(height: 1, color: SeworaColors.borderSoft),
                  ListTile(
                    leading: const Icon(
                      LucideIcons.compass,
                      color: SeworaColors.primaryCoralDark,
                    ),
                    title: const Text('Explore Nearby Tailors'),
                    trailing: const Icon(LucideIcons.chevronRight, size: 18),
                    onTap: () => setState(() => _currentIndex = 1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SeworaGradientButton(
              label: 'Sign Out',
              icon: LucideIcons.logOut,
              onPressed: _logout,
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking});

  final CustomerBooking booking;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SeworaColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SeworaColors.borderSoft),
        boxShadow: [
          BoxShadow(
            color: SeworaColors.textDeepPurple.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SeworaImage(
            imageUrl: booking.imageUrl,
            width: 74,
            height: 78,
            borderRadius: 14,
            fallbackLabel: booking.serviceName,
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
                        booking.serviceName,
                        style: const TextStyle(
                          fontSize: 15,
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
                        color: booking.status.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        booking.status.label,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: booking.status.color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${booking.shopName} • ${booking.tailorName}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: SeworaColors.textMutedPurple,
                  ),
                ),
                if (booking.notes.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    booking.notes,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: SeworaColors.textMutedPurple,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Delivery: ${booking.deliveryDate}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: SeworaColors.textDeepPurple,
                      ),
                    ),
                    Text(
                      '₹${booking.amount}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: SeworaColors.primaryCoralPink,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MeasurementCard extends StatelessWidget {
  const _MeasurementCard({required this.profile});

  final MeasurementProfile profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SeworaColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SeworaColors.borderSoft),
        boxShadow: [
          BoxShadow(
            color: SeworaColors.textDeepPurple.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: profile.accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  LucideIcons.ruler,
                  size: 18,
                  color: profile.accentColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.profileName,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: SeworaColors.textDeepPurple,
                      ),
                    ),
                    Text(
                      '${profile.garmentType} • ${profile.updatedAt}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: SeworaColors.textMutedPurple,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: profile.measurements.entries.map((entry) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: SeworaColors.backgroundCream,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: SeworaColors.borderSoft),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.key,
                      style: const TextStyle(
                        fontSize: 11,
                        color: SeworaColors.textMutedPurple,
                      ),
                    ),
                    Text(
                      entry.value,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: SeworaColors.textDeepPurple,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          if (profile.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Note: ${profile.notes}',
              style: const TextStyle(
                fontSize: 12,
                color: SeworaColors.textMutedPurple,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileMetric extends StatelessWidget {
  const _ProfileMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: SeworaColors.backgroundCream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SeworaColors.borderSoft),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: SeworaColors.primaryCoralPink,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              color: SeworaColors.textMutedPurple,
            ),
          ),
        ],
      ),
    );
  }
}
