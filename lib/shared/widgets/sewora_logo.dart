import 'package:material_ui/material_ui.dart';
import '../../core/theme/sewora_colors.dart';

/// Brand logo featuring a needle-and-thread emblem and SEWORA wordmark.
class SeworaLogo extends StatelessWidget {
  const SeworaLogo({
    super.key,
    this.iconSize = 38,
    this.fontSize = 22,
    this.showTagline = false,
    this.lightText = false,
  });

  final double iconSize;
  final double fontSize;
  final bool showTagline;
  final bool lightText;

  @override
  Widget build(BuildContext context) {
    final titleColor =
        lightText ? SeworaColors.white : SeworaColors.textDeepPurple;
    final subtitleColor = lightText
        ? SeworaColors.white.withValues(alpha: 0.85)
        : SeworaColors.textMutedPurple;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            gradient: SeworaColors.brandGradient,
            borderRadius: BorderRadius.circular(iconSize * 0.32),
            boxShadow: [
              BoxShadow(
                color: SeworaColors.primaryCoralPink.withValues(alpha: 0.28),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: CustomPaint(
            painter: _NeedleThreadPainter(),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'SEWORA',
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
                color: titleColor,
                height: 1.1,
              ),
            ),
            if (showTagline)
              Text(
                'Your Style, Our Stitch.',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: subtitleColor,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _NeedleThreadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Flowing S-curve thread
    final threadPaint = Paint()
      ..color = SeworaColors.accentPeach
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.065
      ..strokeCap = StrokeCap.round;

    final threadPath = Path()
      ..moveTo(w * 0.22, h * 0.72)
      ..cubicTo(
        w * 0.14,
        h * 0.44,
        w * 0.56,
        h * 0.68,
        w * 0.72,
        h * 0.28,
      );
    canvas.drawPath(threadPath, threadPaint);

    // Diagonal sewing needle
    final needlePaint = Paint()
      ..color = SeworaColors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.08
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(w * 0.28, h * 0.72),
      Offset(w * 0.74, h * 0.24),
      needlePaint,
    );

    // Needle eye
    final eyePaint = Paint()
      ..color = SeworaColors.primaryCoralDark
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.69, h * 0.29), w * 0.038, eyePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
