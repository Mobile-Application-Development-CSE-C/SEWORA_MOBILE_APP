import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/sewora_colors.dart';

/// Displays a tailoring photograph with rounded corners, loading state, and error fallback.
class SeworaImage extends StatelessWidget {
  const SeworaImage({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.borderRadius = 18,
    this.fit = BoxFit.cover,
    this.fallbackLabel = 'SEWORA Studio',
  });

  final String imageUrl;
  final double? height;
  final double? width;
  final double borderRadius;
  final BoxFit fit;
  final String fallbackLabel;

  bool get _isAsset => imageUrl.startsWith('assets/');

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: SeworaColors.textDeepPurple.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: _isAsset
            ? Image.asset(
                imageUrl,
                height: height,
                width: width,
                fit: fit,
                errorBuilder: (context, error, stackTrace) {
                  return _ErrorPlaceholder(
                    height: height,
                    width: width,
                    label: fallbackLabel,
                  );
                },
              )
            : Image.network(
          imageUrl,
          height: height,
          width: width,
          fit: fit,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) {
              return AnimatedOpacity(
                opacity: 1,
                duration: const Duration(milliseconds: 280),
                child: child,
              );
            }
            return _LoadingPlaceholder(
              height: height,
              width: width,
              progress: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return _ErrorPlaceholder(
              height: height,
              width: width,
              label: fallbackLabel,
            );
          },
        ),
      ),
    );
  }
}

class _LoadingPlaceholder extends StatelessWidget {
  const _LoadingPlaceholder({
    this.height,
    this.width,
    this.progress,
  });

  final double? height;
  final double? width;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: const BoxDecoration(
        gradient: SeworaColors.warmHeroGradient,
      ),
      child: Center(
        child: SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 2.3,
            color: SeworaColors.primaryCoralPink,
          ),
        ),
      ),
    );
  }
}

class _ErrorPlaceholder extends StatelessWidget {
  const _ErrorPlaceholder({
    this.height,
    this.width,
    required this.label,
  });

  final double? height;
  final double? width;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        gradient: SeworaColors.warmHeroGradient,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: SeworaColors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              LucideIcons.scissors,
              color: SeworaColors.primaryCoralPink,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: SeworaColors.textMutedPurple,
            ),
          ),
        ],
      ),
    );
  }
}
