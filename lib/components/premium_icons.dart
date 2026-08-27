import 'dart:math' as math;
import 'package:flutter/material.dart';

class PremiumNavIcon extends StatelessWidget {
  final String type;
  final bool isSelected;
  final double size;

  const PremiumNavIcon({
    super.key,
    required this.type,
    required this.isSelected,
    this.size = 26.0,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = const Color(0xFF2563EB); // active blue
    final inactiveColor = const Color(0xFF64748B); // inactive slate-500

    final color = isSelected ? activeColor : inactiveColor;

    CustomPainter painter;
    switch (type) {
      case 'trade':
        painter = HomePainter(color: color, isSelected: isSelected);
        break;
      case 'promo':
        painter = OfferPainter(color: color, isSelected: isSelected);
        break;
      case 'activity':
        painter = ActivityPainter(color: color, isSelected: isSelected);
        break;
      case 'profile':
      default:
        painter = ProfilePainter(color: color, isSelected: isSelected);
        break;
    }

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: painter),
    );
  }
}

// 1. Home / Trade Icon (House shape matching the uploaded image)
class HomePainter extends CustomPainter {
  final Color color;
  final bool isSelected;

  HomePainter({required this.color, required this.isSelected});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Outer house path
    final path = Path();
    path.moveTo(w * 0.5, h * 0.08); // peak
    path.cubicTo(w * 0.72, h * 0.16, w * 0.94, h * 0.35, w * 0.94, h * 0.52);
    path.lineTo(w * 0.94, h * 0.8);
    path.quadraticBezierTo(w * 0.94, h * 0.94, w * 0.8, h * 0.94);
    path.lineTo(w * 0.2, h * 0.94);
    path.quadraticBezierTo(w * 0.06, h * 0.94, w * 0.06, h * 0.8);
    path.lineTo(w * 0.06, h * 0.52);
    path.cubicTo(w * 0.06, h * 0.35, w * 0.28, h * 0.16, w * 0.5, h * 0.08);
    path.close();

    // Door pill
    final doorWidth = w * 0.14;
    final doorHeight = h * 0.24;
    final doorLeft = w * 0.5 - doorWidth / 2;
    final doorTop = h * 0.58;
    final doorRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(doorLeft, doorTop, doorWidth, doorHeight),
      Radius.circular(doorWidth / 2),
    );

    if (isSelected) {
      paint.style = PaintingStyle.fill;
      final doorPath = Path()..addRRect(doorRRect);
      // Combine: subtract door cutout from house
      final finalPath = Path.combine(PathOperation.difference, path, doorPath);
      canvas.drawPath(finalPath, paint);
    } else {
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 2.2;
      canvas.drawPath(path, paint);
      
      // Draw door outline
      canvas.drawRRect(doorRRect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 2. Offer / Promo Icon (Stylized tag with circular cutout)
class OfferPainter extends CustomPainter {
  final Color color;
  final bool isSelected;

  OfferPainter({required this.color, required this.isSelected});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    canvas.save();
    // Rotate 45 degrees around center to match typical tag
    canvas.translate(w / 2, h / 2);
    canvas.rotate(math.pi / 4);
    canvas.translate(-w / 2, -h / 2);

    final path = Path();
    final tagRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.22, h * 0.14, w * 0.56, h * 0.72),
      Radius.circular(w * 0.14),
    );
    path.addRRect(tagRect);

    // Tag string hole
    final holeCenter = Offset(w * 0.5, h * 0.28);
    final holeRadius = w * 0.08;

    if (isSelected) {
      paint.style = PaintingStyle.fill;
      final holePath = Path()..addOval(Rect.fromCircle(center: holeCenter, radius: holeRadius));
      final finalPath = Path.combine(PathOperation.difference, path, holePath);
      canvas.drawPath(finalPath, paint);
    } else {
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 2.2;
      canvas.drawPath(path, paint);
      // Draw hole circle
      canvas.drawCircle(holeCenter, holeRadius, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 3. Activity / Event Icon (Stylized chart inside rounded frame)
class ActivityPainter extends CustomPainter {
  final Color color;
  final bool isSelected;

  ActivityPainter({required this.color, required this.isSelected});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    final path = Path();
    final outerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.1, h * 0.1, w * 0.8, h * 0.8),
      Radius.circular(w * 0.22),
    );
    path.addRRect(outerRect);

    // Stats Bar Cutouts
    final bar1 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.26, h * 0.52, w * 0.11, h * 0.22),
      Radius.circular(w * 0.04),
    );
    final bar2 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.44, h * 0.38, w * 0.11, h * 0.36),
      Radius.circular(w * 0.04),
    );
    final bar3 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.62, h * 0.24, w * 0.11, h * 0.50),
      Radius.circular(w * 0.04),
    );

    if (isSelected) {
      paint.style = PaintingStyle.fill;
      final cutouts = Path()
        ..addRRect(bar1)
        ..addRRect(bar2)
        ..addRRect(bar3);
      final finalPath = Path.combine(PathOperation.difference, path, cutouts);
      canvas.drawPath(finalPath, paint);
    } else {
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 2.2;
      canvas.drawPath(path, paint);
      // Draw rising bar lines
      canvas.drawLine(Offset(w * 0.315, h * 0.74), Offset(w * 0.315, h * 0.52), paint);
      canvas.drawLine(Offset(w * 0.495, h * 0.74), Offset(w * 0.495, h * 0.38), paint);
      canvas.drawLine(Offset(w * 0.675, h * 0.74), Offset(w * 0.675, h * 0.24), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 4. User / Profile Icon (Torso and Head inside rounded frame)
class ProfilePainter extends CustomPainter {
  final Color color;
  final bool isSelected;

  ProfilePainter({required this.color, required this.isSelected});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    final path = Path();
    final outerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.1, h * 0.1, w * 0.8, h * 0.8),
      Radius.circular(w * 0.22),
    );
    path.addRRect(outerRect);

    // Avatar dimensions
    final headCenter = Offset(w * 0.5, h * 0.38);
    final headRadius = w * 0.12;

    final torsoRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, h * 0.58, w * 0.44, h * 0.2),
      Radius.circular(w * 0.08),
    );

    if (isSelected) {
      paint.style = PaintingStyle.fill;
      final avatarPath = Path()
        ..addOval(Rect.fromCircle(center: headCenter, radius: headRadius))
        ..addRRect(torsoRect);
      final finalPath = Path.combine(PathOperation.difference, path, avatarPath);
      canvas.drawPath(finalPath, paint);
    } else {
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 2.2;
      canvas.drawPath(path, paint);
      // Draw head and torso outlines
      canvas.drawCircle(headCenter, headRadius, paint);
      canvas.drawRRect(torsoRect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
