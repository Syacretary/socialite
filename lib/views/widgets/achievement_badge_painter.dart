import 'dart:math' as math;
import 'package:flutter/material.dart';

class AchievementBadgeVector extends StatelessWidget {
  final String id;
  final bool isUnlocked;
  final Color primaryColor;
  final double size;

  const AchievementBadgeVector({
    super.key,
    required this.id,
    required this.isUnlocked,
    required this.primaryColor,
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AchievementBadgePainter(
          id: id,
          isUnlocked: isUnlocked,
          primaryColor: primaryColor,
        ),
      ),
    );
  }
}

class _AchievementBadgePainter extends CustomPainter {
  final String id;
  final bool isUnlocked;
  final Color primaryColor;

  _AchievementBadgePainter({
    required this.id,
    required this.isUnlocked,
    required this.primaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = Offset(size.width / 2, size.height / 2);

    final mainColor = isUnlocked ? primaryColor : primaryColor.withValues(alpha: 0.36);
    final softFill = isUnlocked
        ? primaryColor.withValues(alpha: 0.12)
        : primaryColor.withValues(alpha: 0.05);
    final detailColor = isUnlocked
        ? primaryColor.withValues(alpha: 0.72)
        : primaryColor.withValues(alpha: 0.24);

    final stroke = Paint()
      ..color = mainColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.042
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final thinStroke = Paint()
      ..color = detailColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.026
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fill = Paint()
      ..color = softFill
      ..style = PaintingStyle.fill;

    final solidFill = Paint()
      ..color = mainColor
      ..style = PaintingStyle.fill;

    switch (id) {
      case 'quiet_day':
        _paintQuietDay(canvas, c, s, stroke, thinStroke, fill, solidFill);
        break;
      case 'old_days':
        _paintOldDays(canvas, c, s, stroke, thinStroke, fill, solidFill);
        break;
      case 'first_boundary':
        _paintFirstBoundary(canvas, c, s, stroke, thinStroke, fill, solidFill);
        break;
      case 'digital_minimalist':
        _paintDigitalMinimalist(canvas, c, s, stroke, thinStroke, fill, solidFill);
        break;
      case 'impulse_breaker':
        _paintImpulseBreaker(canvas, c, s, stroke, thinStroke, fill, solidFill);
        break;
      case 'iron_will':
        _paintIronWill(canvas, c, s, stroke, thinStroke, fill, solidFill);
        break;
      case 'guardian_setup':
        _paintGuardianSetup(canvas, c, s, stroke, thinStroke, fill, solidFill);
        break;
      case 'zen_master':
        _paintZenMaster(canvas, c, s, stroke, thinStroke, fill, solidFill);
        break;
      default:
        canvas.drawCircle(c, s * 0.34, stroke);
    }
  }

  /// "Hari yang sunyi ya?" — Crescent moon + quiet stars + muted phone
  void _paintQuietDay(
    Canvas canvas,
    Offset c,
    double s,
    Paint stroke,
    Paint thinStroke,
    Paint fill,
    Paint solidFill,
  ) {
    // Halo ring
    canvas.drawCircle(c, s * 0.40, thinStroke);

    // Crescent moon on top-left
    final moonPath = Path()
      ..addArc(
        Rect.fromCircle(center: Offset(c.dx - s * 0.06, c.dy - s * 0.04), radius: s * 0.24),
        -math.pi * 0.65,
        math.pi * 1.45,
      )
      ..arcTo(
        Rect.fromCircle(center: Offset(c.dx + s * 0.04, c.dy - s * 0.09), radius: s * 0.19),
        math.pi * 0.72,
        -math.pi * 1.25,
        false,
      )
      ..close();
    canvas.drawPath(moonPath, fill);
    canvas.drawPath(moonPath, stroke);

    // Silenced phone silhouette at bottom-right
    final phoneRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(c.dx + s * 0.16, c.dy + s * 0.14), width: s * 0.20, height: s * 0.28),
      Radius.circular(s * 0.04),
    );
    canvas.drawRRect(phoneRect, fill);
    canvas.drawRRect(phoneRect, stroke);

    // Slash across phone (zero opens)
    canvas.drawLine(
      Offset(c.dx + s * 0.04, c.dy + s * 0.26),
      Offset(c.dx + s * 0.28, c.dy + s * 0.02),
      stroke,
    );

    // Two quiet stars
    _drawStar4(canvas, Offset(c.dx + s * 0.18, c.dy - s * 0.24), s * 0.055, solidFill);
    _drawStar4(canvas, Offset(c.dx - s * 0.28, c.dy + s * 0.18), s * 0.04, solidFill);
  }

  /// "Zaman Dahulu..." — Vintage hourglass locked inside a shield frame
  void _paintOldDays(
    Canvas canvas,
    Offset c,
    double s,
    Paint stroke,
    Paint thinStroke,
    Paint fill,
    Paint solidFill,
  ) {
    // Outer octagon antique frame
    final oct = Path();
    for (int i = 0; i < 8; i++) {
      final a = (i * math.pi / 4) + (math.pi / 8);
      final p = Offset(c.dx + s * 0.42 * math.cos(a), c.dy + s * 0.42 * math.sin(a));
      if (i == 0) {
        oct.moveTo(p.dx, p.dy);
      } else {
        oct.lineTo(p.dx, p.dy);
      }
    }
    oct.close();
    canvas.drawPath(oct, fill);
    canvas.drawPath(oct, thinStroke);

    // Top & bottom hourglass caps
    canvas.drawLine(Offset(c.dx - s * 0.18, c.dy - s * 0.24), Offset(c.dx + s * 0.18, c.dy - s * 0.24), stroke);
    canvas.drawLine(Offset(c.dx - s * 0.18, c.dy + s * 0.24), Offset(c.dx + s * 0.18, c.dy + s * 0.24), stroke);

    // Hourglass bulbs
    final glass = Path()
      ..moveTo(c.dx - s * 0.14, c.dy - s * 0.24)
      ..quadraticBezierTo(c.dx - s * 0.14, c.dy - s * 0.05, c.dx - s * 0.03, c.dy)
      ..quadraticBezierTo(c.dx - s * 0.14, c.dy + s * 0.05, c.dx - s * 0.14, c.dy + s * 0.24)
      ..lineTo(c.dx + s * 0.14, c.dy + s * 0.24)
      ..quadraticBezierTo(c.dx + s * 0.14, c.dy + s * 0.05, c.dx + s * 0.03, c.dy)
      ..quadraticBezierTo(c.dx + s * 0.14, c.dy - s * 0.05, c.dx + s * 0.14, c.dy - s * 0.24)
      ..close();
    canvas.drawPath(glass, stroke);

    // Sand pile at bottom
    final sand = Path()
      ..moveTo(c.dx - s * 0.10, c.dy + s * 0.22)
      ..lineTo(c.dx, c.dy + s * 0.11)
      ..lineTo(c.dx + s * 0.10, c.dy + s * 0.22)
      ..close();
    canvas.drawPath(sand, solidFill);

    // Falling sand dots
    canvas.drawCircle(Offset(c.dx, c.dy + s * 0.04), s * 0.016, solidFill);
    canvas.drawCircle(Offset(c.dx, c.dy + s * 0.08), s * 0.014, solidFill);
  }

  /// "Tarik Garis Batas" — Bold shield + drawn boundary wall
  void _paintFirstBoundary(
    Canvas canvas,
    Offset c,
    double s,
    Paint stroke,
    Paint thinStroke,
    Paint fill,
    Paint solidFill,
  ) {
    final shield = Path()
      ..moveTo(c.dx, c.dy - s * 0.36)
      ..lineTo(c.dx + s * 0.28, c.dy - s * 0.24)
      ..lineTo(c.dx + s * 0.24, c.dy + s * 0.08)
      ..quadraticBezierTo(c.dx + s * 0.18, c.dy + s * 0.28, c.dx, c.dy + s * 0.38)
      ..quadraticBezierTo(c.dx - s * 0.18, c.dy + s * 0.28, c.dx - s * 0.24, c.dy + s * 0.08)
      ..lineTo(c.dx - s * 0.28, c.dy - s * 0.24)
      ..close();
    canvas.drawPath(shield, fill);
    canvas.drawPath(shield, stroke);

    // Bold boundary line drawn across
    canvas.drawLine(
      Offset(c.dx - s * 0.36, c.dy + s * 0.04),
      Offset(c.dx + s * 0.36, c.dy + s * 0.04),
      stroke,
    );

    // Checkmark above line
    final check = Path()
      ..moveTo(c.dx - s * 0.10, c.dy - s * 0.11)
      ..lineTo(c.dx - s * 0.02, c.dy - s * 0.04)
      ..lineTo(c.dx + s * 0.12, c.dy - s * 0.18);
    canvas.drawPath(check, stroke);
  }

  /// "Minimalis Digital" — 5 active lock nodes around a zen circle
  void _paintDigitalMinimalist(
    Canvas canvas,
    Offset c,
    double s,
    Paint stroke,
    Paint thinStroke,
    Paint fill,
    Paint solidFill,
  ) {
    canvas.drawCircle(c, s * 0.22, fill);
    canvas.drawCircle(c, s * 0.22, stroke);

    // Inner zen dot
    canvas.drawCircle(c, s * 0.06, solidFill);

    // 5 orbiting rule nodes connected by thin rays
    for (int i = 0; i < 5; i++) {
      final angle = -math.pi / 2 + (i * 2 * math.pi / 5);
      final inner = Offset(c.dx + s * 0.22 * math.cos(angle), c.dy + s * 0.22 * math.sin(angle));
      final outer = Offset(c.dx + s * 0.36 * math.cos(angle), c.dy + s * 0.36 * math.sin(angle));
      canvas.drawLine(inner, outer, thinStroke);
      canvas.drawCircle(outer, s * 0.055, fill);
      canvas.drawCircle(outer, s * 0.055, stroke);
    }
  }

  /// "Rem Mendadak" — Play reel halted mid-air by a sharp stop/lightning brake
  void _paintImpulseBreaker(
    Canvas canvas,
    Offset c,
    double s,
    Paint stroke,
    Paint thinStroke,
    Paint fill,
    Paint solidFill,
  ) {
    // Speed lines on left
    canvas.drawLine(Offset(c.dx - s * 0.36, c.dy - s * 0.16), Offset(c.dx - s * 0.22, c.dy - s * 0.16), thinStroke);
    canvas.drawLine(Offset(c.dx - s * 0.40, c.dy), Offset(c.dx - s * 0.24, c.dy), thinStroke);
    canvas.drawLine(Offset(c.dx - s * 0.36, c.dy + s * 0.16), Offset(c.dx - s * 0.22, c.dy + s * 0.16), thinStroke);

    // Play triangle (Shorts/Reels symbol)
    final play = Path()
      ..moveTo(c.dx - s * 0.16, c.dy - s * 0.20)
      ..lineTo(c.dx + s * 0.14, c.dy)
      ..lineTo(c.dx - s * 0.16, c.dy + s * 0.20)
      ..close();
    canvas.drawPath(play, fill);
    canvas.drawPath(play, stroke);

    // Vertical brake wall / pause barrier stopping it
    canvas.drawLine(
      Offset(c.dx + s * 0.22, c.dy - s * 0.28),
      Offset(c.dx + s * 0.22, c.dy + s * 0.28),
      stroke,
    );
    canvas.drawLine(
      Offset(c.dx + s * 0.32, c.dy - s * 0.20),
      Offset(c.dx + s * 0.32, c.dy + s * 0.20),
      thinStroke,
    );
  }

  /// "Tahan Banting" — Forged diamond armor deflecting arrows
  void _paintIronWill(
    Canvas canvas,
    Offset c,
    double s,
    Paint stroke,
    Paint thinStroke,
    Paint fill,
    Paint solidFill,
  ) {
    final diamond = Path()
      ..moveTo(c.dx, c.dy - s * 0.38)
      ..lineTo(c.dx + s * 0.32, c.dy)
      ..lineTo(c.dx, c.dy + s * 0.38)
      ..lineTo(c.dx - s * 0.32, c.dy)
      ..close();
    canvas.drawPath(diamond, fill);
    canvas.drawPath(diamond, stroke);

    // Inner core diamond
    final inner = Path()
      ..moveTo(c.dx, c.dy - s * 0.18)
      ..lineTo(c.dx + s * 0.15, c.dy)
      ..lineTo(c.dx, c.dy + s * 0.18)
      ..lineTo(c.dx - s * 0.15, c.dy)
      ..close();
    canvas.drawPath(inner, thinStroke);

    // Crossed resilience lines
    canvas.drawLine(Offset(c.dx - s * 0.24, c.dy - s * 0.24), Offset(c.dx - s * 0.12, c.dy - s * 0.12), thinStroke);
    canvas.drawLine(Offset(c.dx + s * 0.24, c.dy - s * 0.24), Offset(c.dx + s * 0.12, c.dy - s * 0.12), thinStroke);
  }

  /// "Siap Tempur" — Triple-ring radar with 3 permission nodes
  void _paintGuardianSetup(
    Canvas canvas,
    Offset c,
    double s,
    Paint stroke,
    Paint thinStroke,
    Paint fill,
    Paint solidFill,
  ) {
    canvas.drawCircle(c, s * 0.36, thinStroke);
    canvas.drawCircle(c, s * 0.22, fill);
    canvas.drawCircle(c, s * 0.22, stroke);

    // 3 permission nodes at 120° intervals
    for (int i = 0; i < 3; i++) {
      final angle = -math.pi / 2 + (i * 2 * math.pi / 3);
      final p = Offset(c.dx + s * 0.36 * math.cos(angle), c.dy + s * 0.36 * math.sin(angle));
      canvas.drawCircle(p, s * 0.065, solidFill);
    }

    // Center check
    final check = Path()
      ..moveTo(c.dx - s * 0.08, c.dy + s * 0.01)
      ..lineTo(c.dx - s * 0.01, c.dy + s * 0.08)
      ..lineTo(c.dx + s * 0.10, c.dy - s * 0.07);
    canvas.drawPath(check, stroke);
  }

  /// "Master Ketenangan" — Crown + laurel wreath
  void _paintZenMaster(
    Canvas canvas,
    Offset c,
    double s,
    Paint stroke,
    Paint thinStroke,
    Paint fill,
    Paint solidFill,
  ) {
    // Laurel arcs
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: s * 0.40),
      math.pi * 0.18,
      math.pi * 0.64,
      false,
      thinStroke,
    );
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: s * 0.40),
      math.pi * 1.18,
      math.pi * 0.64,
      false,
      thinStroke,
    );

    // Minimalist crown
    final crown = Path()
      ..moveTo(c.dx - s * 0.24, c.dy + s * 0.16)
      ..lineTo(c.dx - s * 0.28, c.dy - s * 0.12)
      ..lineTo(c.dx - s * 0.12, c.dy + s * 0.02)
      ..lineTo(c.dx, c.dy - s * 0.22)
      ..lineTo(c.dx + s * 0.12, c.dy + s * 0.02)
      ..lineTo(c.dx + s * 0.28, c.dy - s * 0.12)
      ..lineTo(c.dx + s * 0.24, c.dy + s * 0.16)
      ..close();
    canvas.drawPath(crown, fill);
    canvas.drawPath(crown, stroke);

    // Crown jewels
    canvas.drawCircle(Offset(c.dx, c.dy - s * 0.27), s * 0.032, solidFill);
    canvas.drawCircle(Offset(c.dx - s * 0.28, c.dy - s * 0.17), s * 0.025, solidFill);
    canvas.drawCircle(Offset(c.dx + s * 0.28, c.dy - s * 0.17), s * 0.025, solidFill);
  }

  void _drawStar4(Canvas canvas, Offset center, double r, Paint paint) {
    final p = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - r)
      ..close();
    canvas.drawPath(p, paint);
  }

  @override
  bool shouldRepaint(covariant _AchievementBadgePainter oldDelegate) {
    return oldDelegate.id != id ||
        oldDelegate.isUnlocked != isUnlocked ||
        oldDelegate.primaryColor != primaryColor;
  }
}
