import 'package:material_ui/material_ui.dart';
import '../../../core/theme/sewora_colors.dart';

/// Reusable empty state card for bookings, measurements, or search results.
class SeworaEmptyState extends StatelessWidget {
  const SeworaEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: SeworaColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: SeworaColors.borderSoft),
        boxShadow: [
          BoxShadow(
            color: SeworaColors.textDeepPurple.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: SeworaColors.warmHeroGradient,
              shape: BoxShape.circle,
              border: Border.all(color: SeworaColors.borderSoft),
            ),
            child: Icon(
              icon,
              size: 30,
              color: SeworaColors.primaryCoralPink,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: SeworaColors.textDeepPurple,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: SeworaColors.textMutedPurple,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
