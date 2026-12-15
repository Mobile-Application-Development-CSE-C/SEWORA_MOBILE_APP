import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/sewora_colors.dart';
import '../../../shared/widgets/sewora_button.dart';
import '../../../shared/widgets/sewora_image.dart';
import '../../../shared/widgets/sewora_logo.dart';

/// Data model for a popular tailoring service card.
class _ServiceItem {
  const _ServiceItem({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.tag,
  });

  final String title;
  final String subtitle;
  final String imageUrl;
  final String tag;
}

/// Data model for a "Why Choose SEWORA?" feature card.
class _FeatureItem {
  const _FeatureItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
}

/// Premium boutique-inspired Landing / Welcome page for SEWORA.
class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;

  static const String _heroImageUrl =
      'https://images.unsplash.com/photo-1556905055-8f358a7a47b2?auto=format&fit=crop&w=1000&q=80';

  static const List<_ServiceItem> _services = [
    _ServiceItem(
      title: 'Blouse Stitching',
      subtitle: 'Bespoke designer cuts, piping, and bridal finishing.',
      imageUrl: 'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=800&q=80',
      tag: 'Bridal & Festive',
    ),
    _ServiceItem(
      title: 'Chudithar Stitching',
      subtitle: 'Tailored comfort with modern necklines and crisp drape.',
      imageUrl: 'assets/images/chudithar_stitching.jpg',
      tag: 'Everyday Elegance',
    ),
    _ServiceItem(
      title: 'Salwar Stitching',
      subtitle: 'Patiala, palazzo, and classic sets stitched to your fit.',
      imageUrl: 'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?auto=format&fit=crop&w=800&q=80',
      tag: 'Custom Fit',
    ),
    _ServiceItem(
      title: 'Custom Dress Designing',
      subtitle: 'Bring sketches or inspiration to life with master tailors.',
      imageUrl: 'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?auto=format&fit=crop&w=800&q=80',
      tag: 'Made to Measure',
    ),
    _ServiceItem(
      title: 'Alteration Services',
      subtitle: 'Precision resizing, hemming, and silhouette refinements.',
      imageUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=800&q=80',
      tag: 'Quick Turnaround',
    ),
    _ServiceItem(
      title: 'Pant Stitching',
      subtitle: 'Structured trousers and tailored bottoms with clean lines.',
      imageUrl: 'https://images.unsplash.com/photo-1594938298603-c8148c4dae35?auto=format&fit=crop&w=800&q=80',
      tag: 'Sharp Tailoring',
    ),
  ];

  static const List<_FeatureItem> _features = [
    _FeatureItem(
      title: 'Smart Tailor Booking',
      description: 'Browse verified boutique tailors by specialty, rating, and availability.',
      icon: LucideIcons.calendarCheck,
      accentColor: SeworaColors.primaryCoralPink,
    ),
    _FeatureItem(
      title: 'Workload-Based Scheduling',
      description: 'Realistic delivery dates calculated from each tailor’s live stitch capacity.',
      icon: LucideIcons.gauge,
      accentColor: SeworaColors.secondaryLavender,
    ),
    _FeatureItem(
      title: 'Measurement Passport',
      description: 'Save your exact body measurements once and reuse them across any order.',
      icon: LucideIcons.ruler,
      accentColor: SeworaColors.accentPeach,
    ),
    _FeatureItem(
      title: 'Order Tracking',
      description:
          'Follow every garment from cutting and stitching to final pressing.',
      icon: LucideIcons.packageCheck,
      accentColor: SeworaColors.primaryCoralPink,
    ),
    _FeatureItem(
      title: 'Design References',
      description: 'Attach moodboards, neckline styles, and fabric notes directly to bookings.',
      icon: LucideIcons.sparkles,
      accentColor: SeworaColors.secondaryLavender,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(context)),
              SliverToBoxAdapter(child: _buildHeroSection(context)),
              SliverToBoxAdapter(child: _buildServicesSection(context)),
              SliverToBoxAdapter(child: _buildFeaturesSection(context)),
              SliverToBoxAdapter(child: _buildBottomCta(context)),
              SliverToBoxAdapter(child: _buildFooter(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isCompact = MediaQuery.of(context).size.width < 400;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: SeworaColors.backgroundCream,
        border: Border(bottom: BorderSide(color: SeworaColors.borderSoft)),
      ),
      child: Row(
        children: [
          SeworaLogo(
            iconSize: isCompact ? 32 : 36,
            fontSize: isCompact ? 18 : 21,
          ),
          const Spacer(),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
            style: TextButton.styleFrom(
              foregroundColor: SeworaColors.textDeepPurple,
              padding: EdgeInsets.symmetric(horizontal: isCompact ? 10 : 14),
            ),
            child: const Text(
              'Login',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 6),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 14 : 18,
                vertical: 10,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Register',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth >= 760;

    final heroText = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: SeworaColors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: SeworaColors.borderSoft),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.sparkles,
                size: 14,
                color: SeworaColors.primaryCoralPink,
              ),
              SizedBox(width: 6),
              Text(
                'Smart Tailor Booking & Workload System',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: SeworaColors.textDeepPurple,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Your Style, Our Stitch.',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            height: 1.15,
            color: SeworaColors.textDeepPurple,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Discover talented tailors, book personalized stitching services and bring your dream designs to life.',
          style: TextStyle(
            fontSize: 15,
            height: 1.6,
            color: SeworaColors.textMutedPurple,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SeworaGradientButton(
              label: 'Get Started',
              icon: LucideIcons.arrowRight,
              expand: false,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
            ),
            OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
              icon: const Icon(LucideIcons.logIn, size: 17),
              label: const Text('Login'),
            ),
          ],
        ),
      ],
    );

    final heroVisual = Stack(
      children: [
        const SeworaImage(
          imageUrl: _heroImageUrl,
          height: 280,
          width: double.infinity,
          borderRadius: 24,
          fallbackLabel: 'Boutique Tailoring Studio',
        ),
        Positioned(
          left: 14,
          bottom: 14,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: SeworaColors.white.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: SeworaColors.textDeepPurple.withValues(alpha: 0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  LucideIcons.scissors,
                  size: 16,
                  color: SeworaColors.primaryCoralPink,
                ),
                SizedBox(width: 8),
                Text(
                  'Bespoke Boutique Craftsmanship',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: SeworaColors.textDeepPurple,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 34),
      decoration: const BoxDecoration(gradient: SeworaColors.warmHeroGradient),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 6, child: heroText),
                    const SizedBox(width: 32),
                    Expanded(flex: 5, child: heroVisual),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [heroText, const SizedBox(height: 26), heroVisual],
                ),
        ),
      ),
    );
  }

  Widget _buildServicesSection(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 900 ? 3 : 2;
    final childAspectRatio = width >= 900 ? 0.86 : 0.72;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 36, 20, 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Popular Services',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: SeworaColors.textDeepPurple,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Curated stitching & designing services crafted to your exact fit.',
                style: TextStyle(
                  fontSize: 14,
                  color: SeworaColors.textMutedPurple,
                ),
              ),
              const SizedBox(height: 20),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _services.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: childAspectRatio,
                ),
                itemBuilder: (context, index) {
                  final service = _services[index];
                  return _ServiceCard(
                    service: service,
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.register),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturesSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Why Choose SEWORA?',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: SeworaColors.textDeepPurple,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Built for effortless customer bookings and balanced tailor workloads.',
                style: TextStyle(
                  fontSize: 14,
                  color: SeworaColors.textMutedPurple,
                ),
              ),
              const SizedBox(height: 18),
              ..._features.map(
                (feature) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _FeatureCard(feature: feature),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomCta(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            decoration: BoxDecoration(
              gradient: SeworaColors.brandGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: SeworaColors.primaryCoralPink.withValues(alpha: 0.25),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'Ready to Create Your Perfect Fit?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: SeworaColors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your favourite style is just a booking away.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.5,
                    color: SeworaColors.white.withValues(alpha: 0.92),
                  ),
                ),
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.register),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SeworaColors.white,
                    foregroundColor: SeworaColors.textDeepPurple,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(LucideIcons.arrowRight, size: 18),
                  label: const Text(
                    'Get Started',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      color: SeworaColors.textDeepPurple,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SeworaLogo(
                iconSize: 34,
                fontSize: 20,
                showTagline: true,
                lightText: true,
              ),
              const SizedBox(height: 16),
              Text(
                'Contact: support@sewora.in  •  +91 98765 43210  •  Bengaluru, India',
                style: TextStyle(
                  fontSize: 12.5,
                  color: SeworaColors.white.withValues(alpha: 0.78),
                ),
              ),
              const SizedBox(height: 8),
              Divider(
                color: SeworaColors.white.withValues(alpha: 0.14),
                height: 24,
              ),
              Text(
                '© 2026 SEWORA. All rights reserved.',
                style: TextStyle(
                  fontSize: 12,
                  color: SeworaColors.white.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.onTap});

  final _ServiceItem service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: SeworaImage(
                  imageUrl: service.imageUrl,
                  width: double.infinity,
                  borderRadius: 14,
                  fallbackLabel: service.title,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: SeworaColors.accentPeach.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      service.tag,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: SeworaColors.textDeepPurple,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    service.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: SeworaColors.textDeepPurple,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    service.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.35,
                      color: SeworaColors.textMutedPurple,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.feature});

  final _FeatureItem feature;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SeworaColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SeworaColors.borderSoft),
        boxShadow: [
          BoxShadow(
            color: SeworaColors.textDeepPurple.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: feature.accentColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              feature.icon,
              size: 22,
              color: feature.accentColor == SeworaColors.accentPeach
                  ? SeworaColors.primaryCoralDark
                  : feature.accentColor,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature.title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: SeworaColors.textDeepPurple,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  feature.description,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: SeworaColors.textMutedPurple,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
