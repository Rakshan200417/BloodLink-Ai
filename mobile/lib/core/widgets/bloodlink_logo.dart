import 'package:flutter/material.dart';

class BloodLinkLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final String? subtitle;

  const BloodLinkLogo({
    super.key,
    this.size = 40,
    this.showText = false,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final iconWidget = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D74B8), Color(0xFF07B2BA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF07B2BA).withValues(alpha: 0.35),
            blurRadius: size * 0.2,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.68, size * 0.68),
          painter: _SplashMatchedLogoPainter(),
        ),
      ),
    );

    if (!showText) return iconWidget;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        iconWidget,
        const SizedBox(width: 12),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'BloodLink',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF67E8F9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'AI',
                    style: TextStyle(
                      color: Color(0xFF042954),
                      fontWeight: FontWeight.w900,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 1),
              Text(
                subtitle!,
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _SplashMatchedLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Draw White Teardrop / Blood Drop (matches splash screen)
    final dropPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(w * 0.5, h * 0.04);
    path.cubicTo(w * 0.88, h * 0.44, w * 0.94, h * 0.72, w * 0.5, h * 0.96);
    path.cubicTo(w * 0.06, h * 0.72, w * 0.12, h * 0.44, w * 0.5, h * 0.04);
    path.close();

    canvas.drawPath(path, dropPaint);

    // Draw ECG Heartbeat Line Across the Drop
    final ecgPaint = Paint()
      ..color = const Color(0xFF0D74B8)
      ..strokeWidth = w * 0.065
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final ecgPath = Path();
    final midY = h * 0.62;
    ecgPath.moveTo(w * 0.22, midY);
    ecgPath.lineTo(w * 0.38, midY);
    ecgPath.lineTo(w * 0.44, midY - h * 0.14);
    ecgPath.lineTo(w * 0.52, midY + h * 0.18);
    ecgPath.lineTo(w * 0.60, midY - h * 0.08);
    ecgPath.lineTo(w * 0.66, midY);
    ecgPath.lineTo(w * 0.78, midY);

    canvas.drawPath(ecgPath, ecgPaint);

    // Red Pulse Dot on the bottom spike (matches splash screen)
    final dotPaint = Paint()
      ..color = const Color(0xFFEF4444)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(w * 0.52, midY + h * 0.18), w * 0.06, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

