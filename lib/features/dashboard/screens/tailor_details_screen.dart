import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/sewora_colors.dart';
import '../../../shared/widgets/sewora_button.dart';
import '../../../shared/widgets/sewora_image.dart';
import '../../../shared/widgets/sewora_snackbar.dart';
import '../models/customer_dashboard_models.dart';

/// Displays detailed information about a selected tailor studio.
class TailorDetailsScreen extends StatefulWidget {
  const TailorDetailsScreen({
    super.key,
    required this.tailor,
  });

  final TailorShop tailor;

  @override
  State<TailorDetailsScreen> createState() => _TailorDetailsScreenState();
}

class _TailorDetailsScreenState extends State<TailorDetailsScreen> {
  late String _selectedService;

  @override
  void initState() {
    super.initState();
    _selectedService = widget.tailor.services.first;
  }

  void _bookSampleSlot() {
    final newBooking = CustomerBooking(
      id: 'SEW-${DateTime.now().millisecond + 2100}',
      tailorName: widget.tailor.ownerName,
      shopName: widget.tailor.shopName,
      serviceName: _selectedService,
      bookingDate: 'Today',
      deliveryDate: widget.tailor.nextAvailableSlot,
      status: BookingStatus.confirmed,
      amount: widget.tailor.startingPrice,
      imageUrl: widget.tailor.imageUrl,
      notes: 'Sample booking created from Tailor Details',
    );

    SeworaSnackBar.showSuccess(
      context,
      'Sample booking added for $_selectedService at ${widget.tailor.shopName}.',
    );
    Navigator.of(context).pop(newBooking);
  }

  @override
  Widget build(BuildContext context) {
    final tailor = widget.tailor;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      SeworaImage(
                        imageUrl: tailor.imageUrl,
                        width: double.infinity,
                        height: 260,
                        borderRadius: 0,
                        fallbackLabel: tailor.shopName,
                      ),
                      Container(
                        height: 260,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              SeworaColors.textDeepPurple.withValues(alpha: 0.35),
                              Colors.transparent,
                              SeworaColors.textDeepPurple.withValues(alpha: 0.72),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 14,
                        left: 14,
                        child: CircleAvatar(
                          backgroundColor:
                              SeworaColors.white.withValues(alpha: 0.92),
                          child: IconButton(
                            tooltip: 'Back',
                            icon: const Icon(
                              LucideIcons.arrowLeft,
                              color: SeworaColors.textDeepPurple,
                              size: 20,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 14,
                        right: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: SeworaColors.white.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: Color(0xFFF59E0B),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${tailor.rating} (${tailor.reviewCount} reviews)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: SeworaColors.textDeepPurple,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 18,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: tailor.workload.color,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Workload: ${tailor.workload.label}',
                                style: const TextStyle(
                                  color: SeworaColors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              tailor.shopName,
                              style: const TextStyle(
                                color: SeworaColors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Master Tailor: ${tailor.ownerName} • ${tailor.distanceKm} km away',
                              style: TextStyle(
                                color: SeworaColors.white.withValues(alpha: 0.9),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _StatTile(
                                icon: LucideIcons.award,
                                value: '${tailor.experienceYears} yrs',
                                label: 'Experience',
                                color: SeworaColors.primaryCoralPink,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatTile(
                                icon: LucideIcons.packageCheck,
                                value: '${tailor.completedOrders}+',
                                label: 'Orders',
                                color: SeworaColors.secondaryLavender,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatTile(
                                icon: LucideIcons.indianRupee,
                                value: '₹${tailor.startingPrice}',
                                label: 'Starting Price',
                                color: SeworaColors.primaryCoralDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'About Studio',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: SeworaColors.textDeepPurple,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tailor.bio,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.55,
                            color: SeworaColors.textMutedPurple,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(
                              LucideIcons.mapPin,
                              size: 16,
                              color: SeworaColors.primaryCoralPink,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                tailor.address,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: SeworaColors.textDeepPurple,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'Select Stitching Service (Sample)',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: SeworaColors.textDeepPurple,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: tailor.services.map((service) {
                            final selected = service == _selectedService;
                            return ChoiceChip(
                              label: Text(service),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _selectedService = service),
                              selectedColor: SeworaColors.primaryCoralPink
                                  .withValues(alpha: 0.16),
                              backgroundColor: SeworaColors.white,
                              side: BorderSide(
                                color: selected
                                    ? SeworaColors.primaryCoralPink
                                    : SeworaColors.borderSoft,
                              ),
                              labelStyle: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? SeworaColors.primaryCoralDark
                                    : SeworaColors.textDeepPurple,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 22),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: SeworaColors.warmHeroGradient,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: SeworaColors.borderSoft),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                LucideIcons.calendarClock,
                                color: SeworaColors.secondaryLavender,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Next Available Measurement Slot',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: SeworaColors.textMutedPurple,
                                      ),
                                    ),
                                    Text(
                                      tailor.nextAvailableSlot,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: SeworaColors.textDeepPurple,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        SeworaGradientButton(
                          label: 'Book Sample Slot ($_selectedService)',
                          icon: LucideIcons.calendarCheck,
                          onPressed: _bookSampleSlot,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: SeworaColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SeworaColors.borderSoft),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: SeworaColors.textDeepPurple,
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
