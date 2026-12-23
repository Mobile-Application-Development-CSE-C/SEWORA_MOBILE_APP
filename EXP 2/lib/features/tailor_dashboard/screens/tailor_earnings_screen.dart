import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/sewora_colors.dart';
import '../models/tailor_dashboard_models.dart';
import '../widgets/tailor_stat_card.dart';

/// Earnings screen clearly distinguishing actually received payments
/// from pending payments and unconfirmed quoted amounts.
class TailorEarningsScreen extends StatelessWidget {
  const TailorEarningsScreen({
    super.key,
    required this.overview,
  });

  final TailorDashboardOverview overview;

  @override
  Widget build(BuildContext context) {
    final completedOrders = overview.orders
        .where((o) => o.status == TailorOrderStatus.completed)
        .toList();
    final completedAmount = completedOrders.fold<double>(
      0,
      (sum, o) => sum + o.amountQuoted,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Earnings & Payments')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount:
                        MediaQuery.of(context).size.width >= 680 ? 4 : 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.15,
                    children: [
                      TailorStatCard(
                        title: 'Total Received',
                        value: TailorFormatters.inr(
                          overview.totalEarningsReceived,
                        ),
                        subtitle: 'Confirmed cash/UPI received',
                        icon: LucideIcons.wallet,
                        accentColor: SeworaColors.successGreen,
                      ),
                      TailorStatCard(
                        title: 'Monthly Received',
                        value: TailorFormatters.inr(
                          overview.monthlyEarningsReceived,
                        ),
                        subtitle: 'This month payments',
                        icon: LucideIcons.trendingUp,
                        accentColor: SeworaColors.primaryCoralPink,
                      ),
                      TailorStatCard(
                        title: 'Completed Orders',
                        value: TailorFormatters.inr(completedAmount),
                        subtitle: '${completedOrders.length} finished orders',
                        icon: LucideIcons.packageCheck,
                        accentColor: SeworaColors.secondaryLavender,
                      ),
                      TailorStatCard(
                        title: 'Pending Payments',
                        value: TailorFormatters.inr(overview.pendingPayments),
                        subtitle: 'Due on confirmed orders',
                        icon: LucideIcons.clock,
                        accentColor: SeworaColors.warningAmber,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: SeworaColors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: SeworaColors.borderSoft),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          LucideIcons.fileText,
                          color: SeworaColors.secondaryLavender,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Quoted (Awaiting Customer Confirmation)',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: SeworaColors.textDeepPurple,
                                ),
                              ),
                              Text(
                                '${TailorFormatters.inr(overview.quotedUnconfirmedAmount)} in pending quotations — not counted as received earnings.',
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
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Order Payment Breakdown',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: SeworaColors.textDeepPurple,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...overview.orders
                      .where((o) => o.amountQuoted > 0)
                      .map((order) {
                    final pending = (order.amountQuoted - order.amountReceived)
                        .clamp(0.0, double.infinity);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: SeworaColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: SeworaColors.borderSoft),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${order.orderCode} • ${order.customerName}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: SeworaColors.textDeepPurple,
                                  ),
                                ),
                                Text(
                                  '${order.category} • ${order.status.label}',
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
                                'Received: ${TailorFormatters.inr(order.amountReceived)}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: SeworaColors.successGreen,
                                ),
                              ),
                              Text(
                                'Quoted: ${TailorFormatters.inr(order.amountQuoted)} • Due: ${TailorFormatters.inr(pending)}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: SeworaColors.textMutedPurple,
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
          ),
        ),
      ),
    );
  }
}
