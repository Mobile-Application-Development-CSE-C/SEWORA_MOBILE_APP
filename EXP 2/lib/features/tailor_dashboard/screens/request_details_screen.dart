import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/sewora_colors.dart';
import '../../../shared/widgets/sewora_button.dart';
import '../../../shared/widgets/sewora_image.dart';
import '../models/tailor_dashboard_models.dart';
import '../widgets/tailor_stat_card.dart';

/// Displays full customer booking request details: measurements, design image,
/// special instructions, and quotation status.
class RequestDetailsScreen extends StatelessWidget {
  const RequestDetailsScreen({
    super.key,
    required this.order,
    required this.onAcceptAndQuote,
    required this.onReject,
  });

  final TailorOrderModel order;
  final VoidCallback onAcceptAndQuote;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Request ${order.orderCode}'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SeworaImage(
                    imageUrl: order.designImage,
                    width: double.infinity,
                    height: 220,
                    borderRadius: 22,
                    fallbackLabel: order.category,
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: SeworaColors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: SeworaColors.borderSoft),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: SeworaColors.primaryCoralPink
                                  .withValues(alpha: 0.14),
                              child: Text(
                                order.customerName.isNotEmpty
                                    ? order.customerName[0].toUpperCase()
                                    : 'C',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: SeworaColors.primaryCoralPink,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order.customerName,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: SeworaColors.textDeepPurple,
                                    ),
                                  ),
                                  Text(
                                    '${order.customerPhone} • ${order.customerEmail}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: SeworaColors.textMutedPurple,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    order.status.color.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                order.status.label,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: order.status.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _InfoPill(
                              icon: LucideIcons.scissors,
                              label: order.category,
                            ),
                            _InfoPill(
                              icon: LucideIcons.clock,
                              label: '${order.estimatedHours}h Complexity',
                            ),
                            _InfoPill(
                              icon: LucideIcons.calendar,
                              label:
                                  'Requested: ${TailorFormatters.shortDate(order.requestedDeliveryDate)}',
                            ),
                          ],
                        ),
                        if (order.specialInstructions.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          const Text(
                            'Special Instructions',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: SeworaColors.textDeepPurple,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            order.specialInstructions,
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.5,
                              color: SeworaColors.textMutedPurple,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: SeworaColors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: SeworaColors.borderSoft),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Customer Measurements',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: SeworaColors.textDeepPurple,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (order.measurements.isEmpty)
                          const Text(
                            'No measurements attached to this request yet.',
                            style: TextStyle(
                              fontSize: 13,
                              color: SeworaColors.textMutedPurple,
                            ),
                          )
                        else
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: order.measurements.entries.map((e) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: SeworaColors.backgroundCream,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: SeworaColors.borderSoft,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      e.key,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: SeworaColors.textMutedPurple,
                                      ),
                                    ),
                                    Text(
                                      e.value,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: SeworaColors.textDeepPurple,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                  if (order.status == TailorOrderStatus.requestReceived) ...[
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).pop();
                              onReject();
                            },
                            icon: const Icon(LucideIcons.x, size: 18),
                            label: const Text('Reject Request'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: SeworaGradientButton(
                            label: 'Accept & Quote',
                            icon: LucideIcons.receipt,
                            onPressed: () {
                              Navigator.of(context).pop();
                              onAcceptAndQuote();
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: SeworaColors.backgroundCream,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: SeworaColors.borderSoft),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: SeworaColors.primaryCoralPink),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: SeworaColors.textDeepPurple,
            ),
          ),
        ],
      ),
    );
  }
}
