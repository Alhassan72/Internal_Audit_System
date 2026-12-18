import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class GizaLogo extends StatelessWidget {
  final double size;
  final bool showSubtext;

  const GizaLogo({
    super.key,
    this.size = 44,
    this.showSubtext = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      padding: EdgeInsets.all(size * 0.14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: CustomPaint(
              painter: _GizaPyramidPainter(),
              child: const SizedBox.expand(),
            ),
          ),
          SizedBox(height: size * 0.04),
          Text(
            'GIZA',
            style: TextStyle(
              color: AppColors.primaryMaroon,
              fontWeight: FontWeight.w900,
              fontSize: size * 0.2,
              letterSpacing: 0.8,
              height: 1,
            ),
          ),
          if (showSubtext) ...[
            const SizedBox(height: 2),
            Text(
              'SPINNING & WEAVING',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: size * 0.075,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _GizaPyramidPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final maroonPaint = Paint()
      ..color = AppColors.primaryMaroon
      ..style = PaintingStyle.fill;

    final goldPaint = Paint()
      ..color = AppColors.goldAccent
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width * 0.5, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, maroonPaint);

    final innerPath = Path()
      ..moveTo(size.width * 0.5, size.height * 0.25)
      ..lineTo(size.width * 0.72, size.height * 0.85)
      ..lineTo(size.width * 0.28, size.height * 0.85)
      ..close();

    canvas.drawPath(innerPath, goldPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
