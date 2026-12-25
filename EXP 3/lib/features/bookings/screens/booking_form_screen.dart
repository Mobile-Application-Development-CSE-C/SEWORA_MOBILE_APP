import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/sewora_colors.dart';
import '../../../shared/widgets/sewora_button.dart';
import '../../../shared/widgets/sewora_snackbar.dart';
import '../models/booking_model.dart';
import '../services/booking_api_service.dart';

/// Reusable form screen for creating or updating a Tailor Booking in MongoDB.
class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key, this.existingBooking});

  final BookingModel? existingBooking;

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _api = BookingApiService();

  late final TextEditingController _customerNameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _designCtrl;
  late final TextEditingController _amountCtrl;

  late String _dressType;
  late String _bookingStatus;
  late DateTime _bookingDate;
  late DateTime _deliveryDate;
  bool _isSaving = false;

  static const List<String> _dressTypes = [
    'Blouse Stitching',
    'Chudithar Stitching',
    'Salwar Stitching',
    'Custom Dress Design',
    'Alterations',
    'Pant Stitching',
    'Bridal Lehenga',
  ];

  static const List<String> _statuses = [
    'Pending',
    'In Progress',
    'Ready',
    'Delivered',
    'Cancelled',
  ];

  bool get _isEditing => widget.existingBooking != null;

  @override
  void initState() {
    super.initState();
    final b = widget.existingBooking;
    _customerNameCtrl = TextEditingController(text: b?.customerName ?? '');
    _phoneCtrl = TextEditingController(text: b?.phoneNumber ?? '');
    _designCtrl = TextEditingController(text: b?.designDescription ?? '');
    _amountCtrl = TextEditingController(
      text: b != null ? b.estimatedAmount.toStringAsFixed(0) : '',
    );
    _dressType = (b != null && _dressTypes.contains(b.dressType))
        ? b.dressType
        : _dressTypes.first;
    _bookingStatus = (b != null && _statuses.contains(b.bookingStatus))
        ? b.bookingStatus
        : _statuses.first;
    _bookingDate = b?.bookingDate ?? DateTime.now();
    _deliveryDate =
        b?.deliveryDate ?? DateTime.now().add(const Duration(days: 5));
  }

  @override
  void dispose() {
    _customerNameCtrl.dispose();
    _phoneCtrl.dispose();
    _designCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$d-$m-$y';
  }

  Future<void> _pickDate({required bool isBookingDate}) async {
    final initial = isBookingDate ? _bookingDate : _deliveryDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked == null) return;
    setState(() {
      if (isBookingDate) {
        _bookingDate = picked;
        if (_deliveryDate.isBefore(_bookingDate)) {
          _deliveryDate = _bookingDate.add(const Duration(days: 3));
        }
      } else {
        _deliveryDate = picked;
      }
    });
  }

  Future<void> _saveBooking() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final booking = BookingModel(
      id: widget.existingBooking?.id,
      customerName: _customerNameCtrl.text.trim(),
      phoneNumber: _phoneCtrl.text.trim(),
      dressType: _dressType,
      designDescription: _designCtrl.text.trim(),
      bookingDate: _bookingDate,
      deliveryDate: _deliveryDate,
      estimatedAmount: double.parse(_amountCtrl.text.trim()),
      bookingStatus: _bookingStatus,
    );

    try {
      if (_isEditing && widget.existingBooking?.id != null) {
        await _api.updateBooking(widget.existingBooking!.id!, booking);
      } else {
        await _api.createBooking(booking);
      }
      if (!mounted) return;
      SeworaSnackBar.showSuccess(
        context,
        _isEditing
            ? 'Booking updated in MongoDB!'
            : 'Booking saved to MongoDB!',
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      SeworaSnackBar.showError(
        context,
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SeworaColors.backgroundCream,
      appBar: AppBar(
        backgroundColor: SeworaColors.white,
        elevation: 0,
        title: Text(
          _isEditing ? 'Edit Booking' : 'New Tailor Booking',
          style: const TextStyle(
            color: SeworaColors.textDeepPurple,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: SeworaColors.textDeepPurple),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: SeworaColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: SeworaColors.borderSoft),
              boxShadow: [
                BoxShadow(
                  color: SeworaColors.textDeepPurple.withValues(alpha: 0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _customerNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Customer Name',
                      prefixIcon: Icon(LucideIcons.user),
                    ),
                    validator: (v) => (v == null || v.trim().length < 2)
                        ? 'Enter customer name (min 2 chars)'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(LucideIcons.phone),
                    ),
                    validator: (v) => (v == null || v.trim().length < 7)
                        ? 'Enter a valid phone number'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _dressType,
                    decoration: const InputDecoration(
                      labelText: 'Dress Type',
                      prefixIcon: Icon(LucideIcons.scissors),
                    ),
                    items: _dressTypes
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _dressType = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _designCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Design Description',
                      prefixIcon: Icon(LucideIcons.fileText),
                      alignLabelWithHint: true,
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter design description'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(isBookingDate: true),
                          icon: const Icon(LucideIcons.calendar, size: 18),
                          label: Text('Book: ${_formatDate(_bookingDate)}'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(isBookingDate: false),
                          icon: const Icon(LucideIcons.calendarCheck, size: 18),
                          label: Text('Due: ${_formatDate(_deliveryDate)}'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _amountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Estimated Amount (₹)',
                      prefixIcon: Icon(LucideIcons.indianRupee),
                    ),
                    validator: (v) {
                      final parsed = double.tryParse((v ?? '').trim());
                      if (parsed == null || parsed < 0) {
                        return 'Enter a valid amount';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _bookingStatus,
                    decoration: const InputDecoration(
                      labelText: 'Booking Status',
                      prefixIcon: Icon(LucideIcons.tag),
                    ),
                    items: _statuses
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _bookingStatus = v);
                    },
                  ),
                  const SizedBox(height: 22),
                  SeworaGradientButton(
                    label: _isEditing ? 'Update Booking' : 'Save Booking',
                    icon: _isEditing ? LucideIcons.check : LucideIcons.plus,
                    isLoading: _isSaving,
                    onPressed: _saveBooking,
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
