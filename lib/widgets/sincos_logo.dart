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
    final cyanColor = isDark ? const Color(0xFF38BDF8) : const Color(0xFF00A2B9);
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
                Text(
                  'SINCOS',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: size * 0.54,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                    color: cyanColor,
                  ),
                ),
                SizedBox(width: size * 0.2),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: size * 0.18,
                    vertical: size * 0.06,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00A2B9),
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
    final cyanColor = isDark ? const Color(0xFF38BDF8) : const Color(0xFF00A2B9);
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
            Text(
              'SINCOS',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: size * 0.36,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
                color: cyanColor,
              ),
            ),
            SizedBox(width: size * 0.12),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: size * 0.14,
                vertical: size * 0.05,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF00A2B9),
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

/// Komponen ikon/badge logo berbasis tipografi "SINCOS" berwarna Cyan.
class SincosLogoIcon extends StatelessWidget {
  final double size;

  const SincosLogoIcon({
    super.key,
    this.size = 36,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size * 1.5,
      height: size,
      padding: EdgeInsets.symmetric(
        horizontal: size * 0.14,
        vertical: size * 0.08,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F7FA),
        borderRadius: BorderRadius.circular(size * 0.24),
        border: Border.all(
          color: const Color(0xFF00A2B9).withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      child: const Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'SINCOS',
            style: TextStyle(
              fontFamily: 'Inter',
              color: Color(0xFF00A2B9),
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
