import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/sewora_colors.dart';
import '../../../shared/widgets/sewora_button.dart';
import '../../../shared/widgets/sewora_logo.dart';
import '../../../shared/widgets/sewora_snackbar.dart';
import '../services/workload_isolate_service.dart';

/// EXP 5: Multithreading demonstration screen using Dart Isolates.
class MultithreadingScreen extends StatefulWidget {
  const MultithreadingScreen({super.key});

  @override
  State<MultithreadingScreen> createState() => _MultithreadingScreenState();
}

class _MultithreadingScreenState extends State<MultithreadingScreen> {
  bool _isProcessing = false;
  String _status = 'Idle — Ready to compute in background isolate';
  int _uiTapCounter = 0;
  int _selectedBookings = 25000;
  WorkloadComputationResult? _result;

  Future<void> _startBackgroundTask() async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _status = 'Running CPU-intensive task in Dart Isolate...';
      _result = null;
    });

    try {
      final result = await WorkloadIsolateService.runWorkloadAnalysis(
        bookingCount: _selectedBookings,
      );
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _status = 'Completed in ${result.elapsedMilliseconds} ms';
        _result = result;
      });
      SeworaSnackBar.showSuccess(
        context,
        'Processed ${result.bookingsProcessed} bookings in background isolate!',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _status = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SeworaColors.backgroundCream,
      appBar: AppBar(
        backgroundColor: SeworaColors.white,
        elevation: 0,
        title: const SeworaLogo(iconSize: 28, fontSize: 18),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: SeworaColors.secondaryLavender.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  LucideIcons.cpu,
                  size: 14,
                  color: SeworaColors.secondaryLavender,
                ),
                SizedBox(width: 6),
                Text(
                  'EXP 5',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: SeworaColors.textDeepPurple,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTaskControlCard(),
              const SizedBox(height: 16),
              _buildUiResponsivenessCard(),
              const SizedBox(height: 16),
              if (_isProcessing) _buildLoadingCard(),
              if (_result != null) _buildResultCard(_result!),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskControlCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SeworaColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SeworaColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Tailoring Workload Isolate Calculator',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: SeworaColors.textDeepPurple,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Offloads heavy booking & stitch-matrix calculations to a separate Dart Isolate so the UI stays smooth.',
            style: TextStyle(
              fontSize: 13,
              color: SeworaColors.textMutedPurple,
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<int>(
            initialValue: _selectedBookings,
            decoration: const InputDecoration(
              labelText: 'Booking Batch Size',
              prefixIcon: Icon(LucideIcons.layers),
            ),
            items: const [
              DropdownMenuItem(value: 15000, child: Text('15,000 Bookings')),
              DropdownMenuItem(value: 25000, child: Text('25,000 Bookings')),
              DropdownMenuItem(value: 50000, child: Text('50,000 Bookings')),
            ],
            onChanged: _isProcessing
                ? null
                : (v) {
                    if (v != null) setState(() => _selectedBookings = v);
                  },
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: (_isProcessing
                      ? SeworaColors.warningAmber
                      : _result != null
                          ? SeworaColors.successGreen
                          : SeworaColors.secondaryLavender)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  _isProcessing
                      ? LucideIcons.loader
                      : _result != null
                          ? LucideIcons.checkCircle2
                          : LucideIcons.info,
                  size: 18,
                  color: SeworaColors.textDeepPurple,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Status: $_status',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: SeworaColors.textDeepPurple,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SeworaGradientButton(
            label: _isProcessing
                ? 'Computing in Isolate...'
                : 'Start Background Computation',
            icon: LucideIcons.play,
            isLoading: _isProcessing,
            onPressed: _isProcessing ? null : _startBackgroundTask,
          ),
        ],
      ),
    );
  }

  Widget _buildUiResponsivenessCard() {
    return Container(
      padding: const EdgeInsets.all(16),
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
                const Text(
                  'UI Thread Responsiveness Test',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: SeworaColors.textDeepPurple,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Main thread taps: $_uiTapCounter',
                  style: const TextStyle(
                    fontSize: 13,
                    color: SeworaColors.textMutedPurple,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => setState(() => _uiTapCounter++),
            style: ElevatedButton.styleFrom(
              backgroundColor: SeworaColors.secondaryLavender,
              foregroundColor: SeworaColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Tap UI'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: SeworaColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SeworaColors.borderSoft),
      ),
      child: const Column(
        children: [
          CircularProgressIndicator(color: SeworaColors.primaryCoralPink),
          SizedBox(height: 14),
          Text(
            'Processing tailoring workload in Dart Isolate...',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: SeworaColors.textDeepPurple,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(WorkloadComputationResult r) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SeworaColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SeworaColors.successGreen.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(LucideIcons.sparkles, color: SeworaColors.primaryCoralPink),
              SizedBox(width: 8),
              Text(
                'Isolate Computation Result',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: SeworaColors.textDeepPurple,
                ),
              ),
            ],
          ),
          const Divider(height: 22),
          _metricRow('Bookings Processed', '${r.bookingsProcessed}'),
          _metricRow('Total Stitching Hours', '${r.totalStitchingHours} hrs'),
          _metricRow('Estimated Revenue', '₹${r.estimatedRevenue.toStringAsFixed(0)}'),
          _metricRow('Recommended Tailors', '${r.recommendedTailors} tailors'),
          _metricRow('Isolate Execution Time', '${r.elapsedMilliseconds} ms'),
        ],
      ),
    );
  }

  Widget _metricRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: SeworaColors.textMutedPurple),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: SeworaColors.textDeepPurple,
            ),
          ),
        ],
      ),
    );
  }
}
