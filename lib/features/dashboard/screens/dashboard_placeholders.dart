import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/sewora_colors.dart';
import '../../../shared/widgets/sewora_button.dart';
import '../../../shared/widgets/sewora_logo.dart';
import '../../auth/models/user_model.dart';
import '../../auth/services/secure_storage_service.dart';

/// Placeholder screen for authenticated customers until dashboard modules are built.
class CustomerDashboardPlaceholder extends StatelessWidget {
  const CustomerDashboardPlaceholder({super.key, this.user});

  final UserModel? user;

  @override
  Widget build(BuildContext context) {
    return _DashboardPlaceholderBase(
      user: user,
      badgeLabel: 'Customer Account',
      title: 'Customer Dashboard',
      subtitle:
          'Your personalized tailoring studio, measurement passport, and order tracker will appear here.',
      icon: LucideIcons.shoppingBag,
      accentColor: SeworaColors.primaryCoralPink,
    );
  }
}

/// Placeholder screen for authenticated tailors until dashboard modules are built.
class TailorDashboardPlaceholder extends StatelessWidget {
  const TailorDashboardPlaceholder({super.key, this.user});

  final UserModel? user;

  @override
  Widget build(BuildContext context) {
    return _DashboardPlaceholderBase(
      user: user,
      badgeLabel: 'Tailor Studio Account',
      title: 'Tailor Dashboard',
      subtitle:
          'Your booking queue, workload-based scheduler, and stitch progress controls will appear here.',
      icon: LucideIcons.scissors,
      accentColor: SeworaColors.secondaryLavender,
    );
  }
}

class _DashboardPlaceholderBase extends StatelessWidget {
  const _DashboardPlaceholderBase({
    required this.user,
    required this.badgeLabel,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });

  final UserModel? user;
  final String badgeLabel;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  Future<void> _logout(BuildContext context) async {
    await SecureStorageService().clearSession();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.landing,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const SeworaLogo(iconSize: 32, fontSize: 18),
        actions: [
          TextButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(LucideIcons.logOut, size: 18),
            label: const Text('Logout'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: SeworaColors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: SeworaColors.borderSoft),
                boxShadow: [
                  BoxShadow(
                    color: SeworaColors.textDeepPurple.withValues(alpha: 0.06),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 34, color: accentColor),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      badgeLabel,
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user != null ? 'Welcome, ${user!.fullName}' : title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: SeworaColors.textDeepPurple,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: SeworaColors.textMutedPurple,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.5,
                      color: SeworaColors.textMutedPurple,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SeworaGradientButton(
                    label: 'Sign Out',
                    icon: LucideIcons.logOut,
                    onPressed: () => _logout(context),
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
