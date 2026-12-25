import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/sewora_colors.dart';
import '../../../shared/widgets/sewora_button.dart';
import '../../../shared/widgets/sewora_snackbar.dart';
import '../models/booking_model.dart';
import '../services/booking_api_service.dart';
import 'booking_form_screen.dart';

/// Displays all Tailor Bookings from MongoDB with Create, Update, and Delete actions.
class BookingListScreen extends StatefulWidget {
  const BookingListScreen({super.key});

  @override
  State<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends State<BookingListScreen> {
  final _api = BookingApiService();
  List<BookingModel> _bookings = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = await _api.getBookings();
      if (!mounted) return;
      setState(() {
        _bookings = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _openForm({BookingModel? booking}) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BookingFormScreen(existingBooking: booking),
      ),
    );
    if (changed == true) {
      _loadBookings();
    }
  }

  Future<void> _confirmAndDelete(BookingModel booking) async {
    if (booking.id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Delete Booking?'),
        content: Text(
          'Are you sure you want to delete the booking for ${booking.customerName} (${booking.dressType})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: SeworaColors.errorRed,
              foregroundColor: SeworaColors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    try {
      await _api.deleteBooking(booking.id!);
      if (!mounted) return;
      SeworaSnackBar.showSuccess(context, 'Booking deleted from MongoDB.');
      _loadBookings();
    } catch (e) {
      if (!mounted) return;
      SeworaSnackBar.showError(
        context,
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Ready':
      case 'Delivered':
        return SeworaColors.successGreen;
      case 'In Progress':
        return SeworaColors.secondaryLavender;
      case 'Cancelled':
        return SeworaColors.errorRed;
      default:
        return SeworaColors.warningAmber;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SeworaColors.backgroundCream,
      appBar: AppBar(
        backgroundColor: SeworaColors.white,
        elevation: 0,
        title: const Text(
          'Tailor Bookings',
          style: TextStyle(
            color: SeworaColors.textDeepPurple,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: SeworaColors.textDeepPurple),
        actions: [
          IconButton(
            onPressed: _loadBookings,
            icon: const Icon(LucideIcons.refreshCw),
            tooltip: 'Refresh',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: SeworaColors.primaryCoralPink,
        foregroundColor: SeworaColors.white,
        icon: const Icon(LucideIcons.plus),
        label: const Text('New Booking'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                LucideIcons.wifiOff,
                size: 48,
                color: SeworaColors.errorRed,
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: SeworaColors.textMutedPurple),
              ),
              const SizedBox(height: 16),
              SeworaGradientButton(
                label: 'Retry',
                icon: LucideIcons.refreshCw,
                onPressed: _loadBookings,
              ),
            ],
          ),
        ),
      );
    }
    if (_bookings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                LucideIcons.calendarPlus,
                size: 56,
                color: SeworaColors.secondaryLavender,
              ),
              const SizedBox(height: 12),
              const Text(
                'No bookings in MongoDB yet',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: SeworaColors.textDeepPurple,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tap "New Booking" to add your first tailor booking.',
                textAlign: TextAlign.center,
                style: TextStyle(color: SeworaColors.textMutedPurple),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBookings,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        itemCount: _bookings.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final b = _bookings[index];
          final statusColor = _statusColor(b.bookingStatus);
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SeworaColors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: SeworaColors.borderSoft),
              boxShadow: [
                BoxShadow(
                  color: SeworaColors.textDeepPurple.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        b.customerName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: SeworaColors.textDeepPurple,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        b.bookingStatus,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  b.dressType,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: SeworaColors.primaryCoralDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  b.designDescription,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: SeworaColors.textMutedPurple,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      '₹${b.estimatedAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: SeworaColors.textDeepPurple,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => _openForm(booking: b),
                      icon: const Icon(
                        LucideIcons.pencil,
                        size: 20,
                        color: SeworaColors.secondaryLavender,
                      ),
                      tooltip: 'Edit Booking',
                    ),
                    IconButton(
                      onPressed: () => _confirmAndDelete(b),
                      icon: const Icon(
                        LucideIcons.trash2,
                        size: 20,
                        color: SeworaColors.errorRed,
                      ),
                      tooltip: 'Delete Booking',
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
