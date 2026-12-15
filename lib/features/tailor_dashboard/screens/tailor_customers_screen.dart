import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/sewora_colors.dart';
import '../models/tailor_dashboard_models.dart';

/// Displays tailor's customers with contact info, saved measurements,
/// previous orders, and current booking status.
class TailorCustomersScreen extends StatelessWidget {
  const TailorCustomersScreen({
    super.key,
    required this.orders,
  });

  final List<TailorOrderModel> orders;

  List<TailorCustomerSummary> _aggregateCustomers() {
    final map = <String, List<TailorOrderModel>>{};
    for (final order in orders) {
      final key = (order.customerPhone.isNotEmpty
              ? order.customerPhone
              : order.customerName)
          .toLowerCase();
      map.putIfAbsent(key, () => []).add(order);
    }

    return map.values.map((group) {
      final latest = group.first;
      return TailorCustomerSummary(
        name: latest.customerName,
        phone: latest.customerPhone.isNotEmpty
            ? latest.customerPhone
            : 'Not provided',
        email: latest.customerEmail.isNotEmpty
            ? latest.customerEmail
            : 'Not provided',
        savedMeasurements: latest.measurements,
        currentBookingStatus: latest.status,
        previousOrders: group,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final customers = _aggregateCustomers();

    return Scaffold(
      appBar: AppBar(title: const Text('Customer Management')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: customers.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No customer records yet. Incoming booking requests will automatically build your customer directory.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: SeworaColors.textMutedPurple,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(18),
                    itemCount: customers.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final customer = customers[index];
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: SeworaColors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: SeworaColors.borderSoft),
                          boxShadow: [
                            BoxShadow(
                              color: SeworaColors.textDeepPurple
                                  .withValues(alpha: 0.05),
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
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: SeworaColors.primaryCoralPink
                                      .withValues(alpha: 0.14),
                                  child: Text(
                                    customer.name[0].toUpperCase(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: SeworaColors.primaryCoralPink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        customer.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: SeworaColors.textDeepPurple,
                                        ),
                                      ),
                                      Text(
                                        '${customer.phone} • ${customer.email}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: SeworaColors.textMutedPurple,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: customer.currentBookingStatus.color
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    customer.currentBookingStatus.label,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          customer.currentBookingStatus.color,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (customer.savedMeasurements.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              const Text(
                                'Saved Measurements',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: SeworaColors.textDeepPurple,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: customer.savedMeasurements.entries
                                    .map((entry) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: SeworaColors.backgroundCream,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: SeworaColors.borderSoft,
                                      ),
                                    ),
                                    child: Text(
                                      '${entry.key}: ${entry.value}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: SeworaColors.textDeepPurple,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(
                                  LucideIcons.history,
                                  size: 14,
                                  color: SeworaColors.secondaryLavender,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${customer.previousOrders.length} order(s): '
                                  '${customer.previousOrders.map((o) => '${o.orderCode} (${o.category})').join(', ')}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: SeworaColors.textMutedPurple,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}
