import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/sewora_colors.dart';
import '../../../shared/widgets/sewora_button.dart';
import '../models/tailor_dashboard_models.dart';
import '../widgets/tailor_stat_card.dart';

/// Workload Management module: daily working hours, daily capacity,
/// garment complexity estimates, remaining hours, and overloaded day warnings.
class WorkloadManagementScreen extends StatefulWidget {
  const WorkloadManagementScreen({
    super.key,
    required this.profile,
    required this.workload,
    required this.onSaveCapacity,
  });

  final TailorProfileModel profile;
  final WorkloadSummaryModel workload;
  final Future<void> Function(
    double dailyWorkingHours,
    int dailyCapacity,
    Map<String, double> complexityHours,
  ) onSaveCapacity;

  @override
  State<WorkloadManagementScreen> createState() =>
      _WorkloadManagementScreenState();
}

class _WorkloadManagementScreenState extends State<WorkloadManagementScreen> {
  late double _dailyWorkingHours;
  late int _dailyCapacity;
  late Map<String, double> _complexityHours;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _dailyWorkingHours = widget.profile.dailyWorkingHours;
    _dailyCapacity = widget.profile.dailyCapacity;
    _complexityHours = Map<String, double>.from(
      widget.profile.garmentComplexityHours.isNotEmpty
          ? widget.profile.garmentComplexityHours
          : const {
              'Basic Blouse': 2.0,
              'Kurti': 3.0,
              'Bridal Lehenga/Suit': 10.0,
            },
    );
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      await widget.onSaveCapacity(
        _dailyWorkingHours,
        _dailyCapacity,
        _complexityHours,
      );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final workload = widget.workload;

    return Scaffold(
      appBar: AppBar(title: const Text('Workload Management')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 146,
                          child: TailorStatCard(
                            title: "Today's Workload",
                            value:
                                '${workload.todayWorkloadHours.toStringAsFixed(1)}h',
                            subtitle:
                                'of ${_dailyWorkingHours.toStringAsFixed(1)}h daily limit',
                            icon: LucideIcons.gauge,
                            accentColor: SeworaColors.primaryCoralPink,
                            progress: _dailyWorkingHours > 0
                                ? workload.todayWorkloadHours /
                                    _dailyWorkingHours
                                : 0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 146,
                          child: TailorStatCard(
                            title: 'Remaining Today',
                            value:
                                '${workload.todayRemainingHours.toStringAsFixed(1)}h',
                            subtitle:
                                'Capacity: $_dailyCapacity orders/day',
                            icon: LucideIcons.clock,
                            accentColor: SeworaColors.secondaryLavender,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (workload.overloadedDays.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: SeworaColors.errorRed.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: SeworaColors.errorRed.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.triangleAlert,
                            color: SeworaColors.errorRed,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Overloaded Days Detected: ${workload.overloadedDays.join(', ')}. '
                              'Avoid confirming additional orders on these dates.',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: SeworaColors.errorRed,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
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
                        const Text(
                          'Daily Capacity Settings',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: SeworaColors.textDeepPurple,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Daily Working Hours',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '${_dailyWorkingHours.toStringAsFixed(0)} hrs/day',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: SeworaColors.primaryCoralPink,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _dailyWorkingHours,
                          min: 2,
                          max: 14,
                          divisions: 12,
                          activeColor: SeworaColors.primaryCoralPink,
                          onChanged: (v) =>
                              setState(() => _dailyWorkingHours = v),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Max Orders Per Day',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: _dailyCapacity > 1
                                      ? () => setState(() => _dailyCapacity--)
                                      : null,
                                  icon: const Icon(LucideIcons.minus),
                                ),
                                Text(
                                  '$_dailyCapacity',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                IconButton(
                                  onPressed: _dailyCapacity < 15
                                      ? () => setState(() => _dailyCapacity++)
                                      : null,
                                  icon: const Icon(LucideIcons.plus),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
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
                        const Text(
                          'Garment Complexity Estimates (Configurable)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: SeworaColors.textDeepPurple,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ..._complexityHours.entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    entry.key,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: entry.value > 1
                                      ? () => setState(
                                            () => _complexityHours[entry.key] =
                                                entry.value - 0.5,
                                          )
                                      : null,
                                  icon: const Icon(LucideIcons.minus, size: 16),
                                ),
                                Text(
                                  '${entry.value.toStringAsFixed(1)} hrs',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: SeworaColors.secondaryLavender,
                                  ),
                                ),
                                IconButton(
                                  onPressed: entry.value < 24
                                      ? () => setState(
                                            () => _complexityHours[entry.key] =
                                                entry.value + 0.5,
                                          )
                                      : null,
                                  icon: const Icon(LucideIcons.plus, size: 16),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Scheduled Daily Workload',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: SeworaColors.textDeepPurple,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (workload.dailyWorkload.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: SeworaColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: SeworaColors.borderSoft),
                      ),
                      child: const Text(
                        'No active orders scheduled yet. Confirmed orders will appear in your daily workload breakdown.',
                        style: TextStyle(
                          fontSize: 13,
                          color: SeworaColors.textMutedPurple,
                        ),
                      ),
                    )
                  else
                    ...workload.dailyWorkload.map((day) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: SeworaColors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: day.isOverloaded
                                ? SeworaColors.errorRed
                                : SeworaColors.borderSoft,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  day.date,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: SeworaColors.textDeepPurple,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: day.isOverloaded
                                        ? SeworaColors.errorRed
                                            .withValues(alpha: 0.12)
                                        : SeworaColors.successGreen
                                            .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    day.isOverloaded
                                        ? 'Overloaded (${day.assignedHours}h)'
                                        : '${day.assignedHours}h / ${_dailyWorkingHours.toStringAsFixed(0)}h',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: day.isOverloaded
                                          ? SeworaColors.errorRed
                                          : SeworaColors.successGreen,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${day.orderCount} order(s) • ${day.remainingHours}h remaining',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: SeworaColors.textMutedPurple,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  const SizedBox(height: 18),
                  SeworaGradientButton(
                    label: _isSaving ? 'Saving...' : 'Save Workload Settings',
                    isLoading: _isSaving,
                    icon: LucideIcons.save,
                    onPressed: _save,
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
