import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/sewora_colors.dart';
import '../../../shared/widgets/sewora_button.dart';
import '../../../shared/widgets/sewora_logo.dart';
import '../../../shared/widgets/sewora_snackbar.dart';
import '../services/notification_service.dart';

class NotificationLogItem {
  const NotificationLogItem({
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
  });

  final String title;
  final String message;
  final String type;
  final String timestamp;
}

/// EXP 4: Notification Manager screen for SEWORA.
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final _customerCtrl = TextEditingController(text: 'Ananya');
  final _dressCtrl = TextEditingController(text: 'Bridal Blouse Stitching');
  final List<NotificationLogItem> _logs = [];

  bool _permissionGranted = false;
  int _selectedDelaySeconds = 5;

  @override
  void initState() {
    super.initState();
    NotificationService.instance.initialize();
  }

  @override
  void dispose() {
    _customerCtrl.dispose();
    _dressCtrl.dispose();
    super.dispose();
  }

  String _nowFormatted() {
    final now = DateTime.now();
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute.toString().padLeft(2, '0');
    final s = now.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  Future<void> _requestPermission() async {
    final granted = await NotificationService.instance.requestPermission();
    if (!mounted) return;
    setState(() => _permissionGranted = granted);
    if (granted) {
      SeworaSnackBar.showSuccess(context, 'Notification permission granted!');
    } else {
      SeworaSnackBar.showError(context, 'Notification permission denied.');
    }
  }

  Future<void> _triggerInstantNotification() async {
    const title = 'SEWORA – Booking Confirmed';
    const message = 'Your tailoring booking has been successfully confirmed!';
    await NotificationService.instance.showInstantNotification(
      id: 101,
      title: title,
      body: message,
    );
    if (!mounted) return;
    setState(() {
      _logs.insert(
        0,
        NotificationLogItem(
          title: title,
          message: message,
          type: 'Instant',
          timestamp: _nowFormatted(),
        ),
      );
    });
    SeworaSnackBar.showSuccess(context, 'Instant notification sent!');
  }

  Future<void> _createBookingAndNotify() async {
    final customer = _customerCtrl.text.trim().isEmpty
        ? 'Customer'
        : _customerCtrl.text.trim();
    final dress = _dressCtrl.text.trim().isEmpty
        ? 'Custom Dress'
        : _dressCtrl.text.trim();

    await NotificationService.instance.showBookingConfirmedNotification(
      customerName: customer,
      dressType: dress,
    );
    if (!mounted) return;
    setState(() {
      _logs.insert(
        0,
        NotificationLogItem(
          title: 'SEWORA – Booking Confirmed',
          message:
              'Hi $customer, your $dress tailoring booking has been successfully confirmed!',
          type: 'Booking Event',
          timestamp: _nowFormatted(),
        ),
      );
    });
    SeworaSnackBar.showSuccess(
      context,
      'Booking created & confirmation notification triggered!',
    );
  }

  Future<void> _scheduleDeliveryReminder() async {
    final customer = _customerCtrl.text.trim().isEmpty
        ? 'Customer'
        : _customerCtrl.text.trim();
    final dress = _dressCtrl.text.trim().isEmpty
        ? 'Custom Dress'
        : _dressCtrl.text.trim();
    final scheduledAt =
        DateTime.now().add(Duration(seconds: _selectedDelaySeconds));

    await NotificationService.instance.scheduleDeliveryReminder(
      id: 202,
      scheduledDateTime: scheduledAt,
      customerName: customer,
      dressType: dress,
    );
    if (!mounted) return;
    setState(() {
      _logs.insert(
        0,
        NotificationLogItem(
          title: 'SEWORA – Delivery Reminder',
          message:
              'Your dress delivery date is approaching. Check your booking details. (Scheduled in ${_selectedDelaySeconds}s)',
          type: 'Scheduled',
          timestamp: _nowFormatted(),
        ),
      );
    });
    SeworaSnackBar.showSuccess(
      context,
      'Delivery reminder scheduled for $_selectedDelaySeconds seconds!',
    );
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
                  LucideIcons.bellRing,
                  size: 14,
                  color: SeworaColors.secondaryLavender,
                ),
                SizedBox(width: 6),
                Text(
                  'EXP 4',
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
              _buildPermissionCard(),
              const SizedBox(height: 16),
              _buildBookingAndInstantCard(),
              const SizedBox(height: 16),
              _buildScheduleCard(),
              const SizedBox(height: 20),
              const Text(
                'Notification History',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: SeworaColors.textDeepPurple,
                ),
              ),
              const SizedBox(height: 10),
              if (_logs.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: SeworaColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: SeworaColors.borderSoft),
                  ),
                  child: const Text(
                    'No notifications triggered yet. Tap a button above to test instant or scheduled notifications.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: SeworaColors.textMutedPurple),
                  ),
                )
              else
                ..._logs.map(_buildLogCard),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SeworaColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SeworaColors.borderSoft),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (_permissionGranted
                      ? SeworaColors.successGreen
                      : SeworaColors.primaryCoralPink)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _permissionGranted ? LucideIcons.bellCheck : LucideIcons.bell,
              color: _permissionGranted
                  ? SeworaColors.successGreen
                  : SeworaColors.primaryCoralPink,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Notification Permission',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: SeworaColors.textDeepPurple,
                  ),
                ),
                Text(
                  _permissionGranted
                      ? 'Enabled for Android Notification Panel'
                      : 'Required on Android 13+ devices',
                  style: const TextStyle(
                    fontSize: 12,
                    color: SeworaColors.textMutedPurple,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: _requestPermission,
            child: const Text('Allow'),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingAndInstantCard() {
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
            'Instant & Booking Notifications',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: SeworaColors.textDeepPurple,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _customerCtrl,
            decoration: const InputDecoration(
              labelText: 'Customer Name',
              prefixIcon: Icon(LucideIcons.user),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _dressCtrl,
            decoration: const InputDecoration(
              labelText: 'Dress Type',
              prefixIcon: Icon(LucideIcons.scissors),
            ),
          ),
          const SizedBox(height: 16),
          SeworaGradientButton(
            label: 'Confirm Booking & Notify',
            icon: LucideIcons.checkCircle2,
            onPressed: _createBookingAndNotify,
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _triggerInstantNotification,
            icon: const Icon(LucideIcons.bellRing, size: 18),
            label: const Text('Trigger Instant Notification'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard() {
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
            'Scheduled Delivery Reminder',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: SeworaColors.textDeepPurple,
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<int>(
            initialValue: _selectedDelaySeconds,
            decoration: const InputDecoration(
              labelText: 'Reminder Delay',
              prefixIcon: Icon(LucideIcons.clock),
            ),
            items: const [
              DropdownMenuItem(value: 5, child: Text('In 5 seconds')),
              DropdownMenuItem(value: 15, child: Text('In 15 seconds')),
              DropdownMenuItem(value: 60, child: Text('In 1 minute')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _selectedDelaySeconds = v);
            },
          ),
          const SizedBox(height: 14),
          SeworaGradientButton(
            label: 'Schedule Delivery Reminder',
            icon: LucideIcons.calendarClock,
            onPressed: _scheduleDeliveryReminder,
          ),
        ],
      ),
    );
  }

  Widget _buildLogCard(NotificationLogItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SeworaColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SeworaColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: SeworaColors.textDeepPurple,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: SeworaColors.primaryCoralPink.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${item.type} • ${item.timestamp}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: SeworaColors.primaryCoralDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item.message,
            style: const TextStyle(
              fontSize: 13,
              color: SeworaColors.textMutedPurple,
            ),
          ),
        ],
      ),
    );
  }
}
