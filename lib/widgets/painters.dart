import 'package:flutter/material.dart';

Path dashPath(Path source, double dash, double gap) {
  final result = Path();
  for (final metric in source.computeMetrics()) {
    var distance = 0.0;
    while (distance < metric.length) {
      final end = (distance + dash).clamp(0, metric.length).toDouble();
      result.addPath(metric.extractPath(distance, end), Offset.zero);
      distance = end + gap;
    }
  }
  return result;
}

class DashCirclePainter extends CustomPainter {
  const DashCirclePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addOval(Rect.fromLTWH(2, 2, size.width - 4, size.height - 4));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawPath(dashPath(path, 7, 7), paint);
  }

  @override
  bool shouldRepaint(covariant DashCirclePainter oldDelegate) => oldDelegate.color != color;
}

class DashedRRectPainter extends CustomPainter {
  const DashedRRectPainter({required this.color, this.radius = 22});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(dashPath(path, 8, 6), paint);
  }

  @override
  bool shouldRepaint(covariant DashedRRectPainter oldDelegate) => oldDelegate.color != color;
}

class StalkPainter extends CustomPainter {
  const StalkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final rect = RRect.fromRectAndCorners(
      Rect.fromLTWH(0, 0, width, size.height),
      topLeft: const Radius.circular(14),
      topRight: const Radius.circular(14),
    );
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF52B373), Color(0xFF52B373), Color(0xFF1B5E3A), Color(0xFF1B5E3A)],
        stops: [0, 0.9, 0.9, 1],
        tileMode: TileMode.repeated,
      ).createShader(Rect.fromLTWH(0, 0, width, 57));
    canvas.drawRRect(rect, paint);

    final leaf = Paint()..color = const Color(0xFF8DDC6E);
    canvas.save();
    canvas.translate(width, 34);
    canvas.rotate(0.22);
    canvas.drawOval(Rect.fromCenter(center: const Offset(30, 0), width: 64, height: 16), leaf);
    canvas.restore();
    canvas.save();
    canvas.translate(0, 90);
    canvas.rotate(3.0);
    canvas.drawOval(Rect.fromCenter(center: const Offset(-30, 0), width: 64, height: 16), leaf);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant StalkPainter oldDelegate) => false;
}
