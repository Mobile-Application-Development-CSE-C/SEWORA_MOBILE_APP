import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/sewora_colors.dart';
import '../../../shared/widgets/sewora_button.dart';
import '../models/tailor_dashboard_models.dart';
import '../widgets/tailor_stat_card.dart';

/// Payload returned by [QuotationFormSheet] when tailor submits a quote.
class QuotationSubmission {
  const QuotationSubmission({
    required this.quotedPrice,
    required this.estimatedDeliveryDate,
    required this.additionalInstructions,
  });

  final double quotedPrice;
  final DateTime estimatedDeliveryDate;
  final String additionalInstructions;
}

/// Modal bottom sheet allowing the tailor to enter price, delivery date, and instructions,
/// with live workload capacity checking before sending the quotation.
class QuotationFormSheet extends StatefulWidget {
  const QuotationFormSheet({
    super.key,
    required this.order,
    required this.workload,
  });

  final TailorOrderModel order;
  final WorkloadSummaryModel workload;

  @override
  State<QuotationFormSheet> createState() => _QuotationFormSheetState();
}

class _QuotationFormSheetState extends State<QuotationFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _priceController = TextEditingController();
  final _instructionsController = TextEditingController();
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.order.requestedDeliveryDate;
    if (widget.order.quotation?.quotedPrice != null) {
      _priceController.text =
          widget.order.quotation!.quotedPrice!.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  double get _existingHoursOnSelectedDate {
    final key = TailorFormatters.isoDate(_selectedDate);
    for (final item in widget.workload.dailyWorkload) {
      if (item.date == key) return item.assignedHours;
    }
    return 0.0;
  }

  double get _projectedHours =>
      _existingHoursOnSelectedDate + widget.order.estimatedHours;

  bool get _exceedsCapacity =>
      _projectedHours > widget.workload.dailyWorkingHours;

  Future<void> _pickDeliveryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(now) ? now : _selectedDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 120)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final price = double.tryParse(_priceController.text.trim()) ?? 0;
    Navigator.of(context).pop(
      QuotationSubmission(
        quotedPrice: price,
        estimatedDeliveryDate: _selectedDate,
        additionalInstructions: _instructionsController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color:
                          SeworaColors.primaryCoralPink.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      LucideIcons.receipt,
                      color: SeworaColors.primaryCoralPink,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Price & Delivery Quotation',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: SeworaColors.textDeepPurple,
                          ),
                        ),
                        Text(
                          '${widget.order.customerName} • ${widget.order.category} (${widget.order.estimatedHours}h est.)',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: SeworaColors.textMutedPurple,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stitching Price (₹)',
                  hintText: 'e.g. 850',
                  prefixIcon: Icon(LucideIcons.indianRupee, size: 18),
                ),
                validator: (value) {
                  final parsed = double.tryParse((value ?? '').trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid price greater than ₹0.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickDeliveryDate,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Estimated Delivery Date',
                    prefixIcon: Icon(LucideIcons.calendar, size: 18),
                    suffixIcon: Icon(LucideIcons.chevronDown, size: 18),
                  ),
                  child: Text(
                    TailorFormatters.shortDate(_selectedDate),
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: SeworaColors.textDeepPurple,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _exceedsCapacity
                      ? SeworaColors.errorRed.withValues(alpha: 0.08)
                      : SeworaColors.successGreen.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _exceedsCapacity
                        ? SeworaColors.errorRed.withValues(alpha: 0.4)
                        : SeworaColors.successGreen.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      _exceedsCapacity
                          ? LucideIcons.triangleAlert
                          : LucideIcons.circleCheck,
                      size: 18,
                      color: _exceedsCapacity
                          ? SeworaColors.errorRed
                          : SeworaColors.successGreen,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _exceedsCapacity
                                ? 'Workload Capacity Warning'
                                : 'Capacity Available',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _exceedsCapacity
                                  ? SeworaColors.errorRed
                                  : SeworaColors.successGreen,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Existing on ${TailorFormatters.shortDate(_selectedDate)}: '
                            '${_existingHoursOnSelectedDate.toStringAsFixed(1)}h + '
                            '${widget.order.estimatedHours.toStringAsFixed(1)}h = '
                            '${_projectedHours.toStringAsFixed(1)}h / '
                            '${widget.workload.dailyWorkingHours.toStringAsFixed(1)}h limit.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: SeworaColors.textDeepPurple,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _instructionsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Additional Instructions for Customer',
                  hintText: 'Lining charges, trial schedule, fabric notes...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Note: Booking becomes confirmed only after the customer accepts your quotation.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: SeworaColors.textMutedPurple,
                ),
              ),
              const SizedBox(height: 18),
              SeworaGradientButton(
                label: 'Send Quotation to Customer',
                icon: LucideIcons.send,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
