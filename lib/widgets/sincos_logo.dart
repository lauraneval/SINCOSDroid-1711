import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Gaya tampilan untuk [SincosLogo].
enum SincosLogoStyle {
  /// Ikon saja (cocok untuk AppBar, top bar, avatar)
  iconOnly,

  /// Format horizontal: Ikon + "SINCOS" + badge "MOBILE"
  horizontal,

  /// Format vertikal: Ikon besar di atas + "SINCOS" + badge "MOBILE" + subjudul
  vertical,
}

/// Widget logo resmi "Sincos Mobile" yang fleksibel, adaptif terhadap tema
/// terang/gelap, dan memiliki rendering tajam di semua resolusi layar mobile.
class SincosLogo extends StatelessWidget {
  /// Ukuran dasar (tinggi logo atau diameter ikon).
  final double size;

  /// Gaya tampilan logo (iconOnly, horizontal, vertical).
  final SincosLogoStyle style;

  /// Apakah logo ditampilkan pada latar belakang gelap (dark surface).
  final bool isDark;

  /// Apakah menampilkan teks subjudul / unit PLN pada format horizontal/vertikal.
  final bool showSubtitle;

  const SincosLogo({
    super.key,
    this.size = 36,
    this.style = SincosLogoStyle.horizontal,
    this.isDark = false,
    this.showSubtitle = false,
  });

  /// Pintasan pembuat ikon saja
  const SincosLogo.icon({
    super.key,
    this.size = 32,
    this.isDark = false,
  })  : style = SincosLogoStyle.iconOnly,
        showSubtitle = false;

  /// Pintasan pembuat logo horizontal
  const SincosLogo.horizontal({
    super.key,
    this.size = 36,
    this.isDark = false,
    this.showSubtitle = false,
  }) : style = SincosLogoStyle.horizontal;

  /// Pintasan pembuat logo vertikal (cocok untuk splash / hero login)
  const SincosLogo.vertical({
    super.key,
    this.size = 80,
    this.isDark = false,
    this.showSubtitle = true,
  }) : style = SincosLogoStyle.vertical;

  @override
  Widget build(BuildContext context) {
    switch (style) {
      case SincosLogoStyle.iconOnly:
        return SincosLogoIcon(size: size);

      case SincosLogoStyle.horizontal:
        return _buildHorizontal(context);

      case SincosLogoStyle.vertical:
        return _buildVertical(context);
    }
  }

  Widget _buildHorizontal(BuildContext context) {
    final titleColor = isDark ? Colors.white : const Color(0xFF0B253A);
    final cosColor = isDark ? const Color(0xFF38BDF8) : const Color(0xFF00A2B9);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SincosLogoIcon(size: size),
        SizedBox(width: size * 0.28),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: size * 0.52,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                    children: [
                      TextSpan(
                        text: 'SIN',
                        style: TextStyle(color: titleColor),
                      ),
                      TextSpan(
                        text: 'COS',
                        style: TextStyle(color: cosColor),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: size * 0.2),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: size * 0.18,
                    vertical: size * 0.06,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00A2B9), Color(0xFF0891B2)],
                    ),
                    borderRadius: BorderRadius.circular(size * 0.2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00A2B9).withValues(alpha: 0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Text(
                    'MOBILE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: size * 0.24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
            if (showSubtitle) ...[
              SizedBox(height: size * 0.04),
              Text(
                'MONITORING MAGANG • PLN IP',
                style: TextStyle(
                  color: subColor,
                  fontSize: size * 0.22,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildVertical(BuildContext context) {
    final titleColor = isDark ? Colors.white : const Color(0xFF0B253A);
    final cosColor = isDark ? const Color(0xFF38BDF8) : const Color(0xFF00A2B9);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SincosLogoIcon(size: size),
        SizedBox(height: size * 0.16),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: size * 0.34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
                children: [
                  TextSpan(
                    text: 'SIN',
                    style: TextStyle(color: titleColor),
                  ),
                  TextSpan(
                    text: 'COS',
                    style: TextStyle(color: cosColor),
                  ),
                ],
              ),
            ),
            SizedBox(width: size * 0.12),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: size * 0.14,
                vertical: size * 0.05,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00A2B9), Color(0xFF0891B2)],
                ),
                borderRadius: BorderRadius.circular(size * 0.14),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00A2B9).withValues(alpha: 0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Text(
                'MOBILE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: size * 0.17,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
        if (showSubtitle) ...[
          SizedBox(height: size * 0.08),
          Text(
            'PT PLN INDONESIA POWER • UBP JATENG 2 ADIPALA',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: subColor,
              fontSize: size * 0.15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ],
    );
  }
}

/// Ikon squircle vektor custom painter yang menggabungkan gelombang
/// Sinusoidal & Cosinusoidal (Sin-Cos) dan kilat energi emas PLN.
class SincosLogoIcon extends StatelessWidget {
  final double size;

  const SincosLogoIcon({
    super.key,
    this.size = 36,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00A2B9).withValues(alpha: 0.25),
            blurRadius: size * 0.2,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.24),
        child: CustomPaint(
          size: Size(size, size),
          painter: _SincosMarkPainter(),
        ),
      ),
    );
  }
}

class _SincosMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // 1. Background gradient (Deep Navy PLN)
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF06182B), Color(0xFF0A2E4C), Color(0xFF08436A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // 2. Cyan ambient radial glow di tengah
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF00E5FF).withValues(alpha: 0.35),
          const Color(0xFF00A2B9).withValues(alpha: 0.15),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: w * 0.45));
    canvas.drawCircle(Offset(cx, cy), w * 0.45, glowPaint);

    // 3. Subtle background sine waves (sin & cos AC)
    final wavePaint1 = Paint()
      ..color = const Color(0xFF00E5FF).withValues(alpha: 0.22)
      ..strokeWidth = w * 0.02
      ..style = PaintingStyle.stroke;
    final wavePath1 = Path();
    for (double x = w * 0.1; x <= w * 0.9; x += 2) {
      final phase = (x - cx) / (w * 0.32) * math.pi;
      final y = cy + math.sin(phase) * (w * 0.14);
      if (x == w * 0.1) {
        wavePath1.moveTo(x, y);
      } else {
        wavePath1.lineTo(x, y);
      }
    }
    canvas.drawPath(wavePath1, wavePaint1);

    // 4. Border rim squircle
    final borderPaint = Paint()
      ..color = const Color(0xFF00E5FF).withValues(alpha: 0.5)
      ..strokeWidth = w * 0.03
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.015, h * 0.015, w * 0.97, h * 0.97),
        Radius.circular(w * 0.22),
      ),
      borderPaint,
    );

    // 5. Stylized "S" wave curves (Sine wave top & Cosine wave bottom)
    final radius = w * 0.33;
    final th = radius * 0.28;

    // Top loop arc (Electric Cyan)
    final topPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF00E5FF), Color(0xFF00A2B9)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(cx - radius, cy - radius, radius * 2, radius))
      ..strokeWidth = th
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final topPath = Path()
      ..addArc(
        Rect.fromLTRB(
          cx - radius * 0.8,
          cy - radius * 0.95,
          cx + radius * 0.8,
          cy + radius * 0.05,
        ),
        math.pi,
        math.pi,
      );
    canvas.drawPath(topPath, topPaint);

    // Bottom loop arc (Teal to Mint)
    final botPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF00A2B9), Color(0xFF10B981)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(cx - radius, cy, radius * 2, radius))
      ..strokeWidth = th
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final botPath = Path()
      ..addArc(
        Rect.fromLTRB(
          cx - radius * 0.8,
          cy - radius * 0.05,
          cx + radius * 0.8,
          cy + radius * 0.95,
        ),
        0,
        math.pi,
      );
    canvas.drawPath(botPath, botPaint);

    // 6. Central Electric Lightning Bolt (PLN Gold)
    final bw = radius * 0.40;
    final bh = radius * 0.94;

    final boltPath = Path()
      ..moveTo(cx + bw * 0.72, cy - bh * 0.50)
      ..lineTo(cx - bw * 0.14, cy - bh * 0.05)
      ..lineTo(cx + bw * 0.38, cy - bh * 0.05)
      ..lineTo(cx - bw * 0.72, cy + bh * 0.50)
      ..lineTo(cx + bw * 0.14, cy + bh * 0.05)
      ..lineTo(cx - bw * 0.38, cy + bh * 0.05)
      ..close();

    // Bolt glow shadow
    final boltGlow = Paint()
      ..color = const Color(0xFFFFD200).withValues(alpha: 0.45)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.03);
    canvas.drawPath(boltPath, boltGlow);

    // Main bolt
    final boltPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFEA00), Color(0xFFFFB300)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(cx - bw, cy - bh / 2, bw * 2, bh))
      ..style = PaintingStyle.fill;
    canvas.drawPath(boltPath, boltPaint);

    // Inner bolt highlight
    final corePath = Path()
      ..moveTo(cx + bw * 0.60, cy - bh * 0.42)
      ..lineTo(cx - bw * 0.04, cy - bh * 0.06)
      ..lineTo(cx + bw * 0.26, cy - bh * 0.06)
      ..lineTo(cx - bw * 0.60, cy + bh * 0.42)
      ..lineTo(cx + bw * 0.04, cy + bh * 0.06)
      ..lineTo(cx - bw * 0.26, cy + bh * 0.06)
      ..close();
    final corePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;
    canvas.drawPath(corePath, corePaint);

    // 7. Terminal node dots
    final nodePaint = Paint()
      ..color = const Color(0xFF00E5FF)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx + radius * 0.8, cy - radius * 0.45), th * 0.45, nodePaint);

    final botNodePaint = Paint()
      ..color = const Color(0xFF10B981)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx - radius * 0.8, cy + radius * 0.45), th * 0.45, botNodePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
