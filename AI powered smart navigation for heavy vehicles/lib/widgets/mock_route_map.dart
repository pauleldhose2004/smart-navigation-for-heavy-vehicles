import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../constants.dart';

class MockRouteMap extends StatelessWidget {
  final String startLabel;
  final String endLabel;
  final double driverProgress; // 0.0 to 1.0

  const MockRouteMap({
    super.key,
    this.startLabel = 'START',
    this.endLabel = 'DEST',
    this.driverProgress = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background Grid
        Container(
          color: const Color(0xFFE5E3DF),
          child: CustomPaint(
            painter: GridPainter(),
            child: Container(),
          ),
        ),
        
        // Simulated Route Path & Driver
        Center(
          child: CustomPaint(
            size: const Size(300, 300),
            painter: RoutePainter(progress: driverProgress),
          ),
        ).animate().fadeIn(duration: 1.seconds),

        // Map Markers (Static)
        Positioned(
          top: 100,
          left: 50,
          child: _MapMarker(label: startLabel, color: AppColors.primary),
        ),
        Positioned(
          bottom: 150,
          right: 50,
          child: _MapMarker(label: endLabel, color: AppColors.secondary),
        ),
      ],
    );
  }
}

class _MapMarker extends StatelessWidget {
  final String label;
  final Color color;

  const _MapMarker({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(Icons.location_on, color: color, size: 40)
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .slideY(begin: 0, end: -0.2, duration: 1.seconds),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: color),
          ),
          child: Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Draw Parks
    final parkPaint = Paint()..color = const Color(0xFFC5E8B7);
    canvas.drawRect(Rect.fromLTWH(size.width * 0.2, size.height * 0.2, 100, 80), parkPaint);
    canvas.drawRect(Rect.fromLTWH(size.width * 0.6, size.height * 0.5, 120, 150), parkPaint);
    canvas.drawRect(Rect.fromLTWH(size.width * 0.1, size.height * 0.7, 80, 60), parkPaint);

    // Draw Grid (Streets)
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 10; // Wider to look like streets

    const double gridSize = 40;

    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RoutePainter extends CustomPainter {
  final double progress;

  RoutePainter({this.progress = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(size.width * 0.2, size.height * 0.2);
    path.lineTo(size.width * 0.5, size.height * 0.2);
    path.lineTo(size.width * 0.5, size.height * 0.6);
    path.lineTo(size.width * 0.8, size.height * 0.8);

    // Draw Glow
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary.withValues(alpha: 0.3)
        ..strokeWidth = 12
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    canvas.drawPath(path, paint);

    // Draw POIs (Gas Stations)
    _drawPOI(canvas, size.width * 0.5, size.height * 0.4, Icons.local_gas_station);
    _drawPOI(canvas, size.width * 0.65, size.height * 0.7, Icons.restaurant);

    // Draw Moving Arrow
    if (progress > 0) {
      final metrics = path.computeMetrics().toList();
      if (metrics.isNotEmpty) {
        final metric = metrics.first;
        final distance = metric.length * progress;
        final tangent = metric.getTangentForOffset(distance);

        if (tangent != null) {
          final arrowPath = Path();
          arrowPath.moveTo(0, -10);
          arrowPath.lineTo(8, 10);
          arrowPath.lineTo(0, 6);
          arrowPath.lineTo(-8, 10);
          arrowPath.close();

          canvas.save();
          canvas.translate(tangent.position.dx, tangent.position.dy);
          canvas.rotate(-tangent.angle + 3.14159 / 2); // Rotate to face direction
          
          // Draw Arrow Circle Background
          canvas.drawCircle(Offset.zero, 15, Paint()..color = Colors.white..style = PaintingStyle.fill);
          canvas.drawCircle(Offset.zero, 15, Paint()..color = Colors.blue.withValues(alpha: 0.3)..style = PaintingStyle.stroke..strokeWidth = 2);

          // Draw Arrow
          canvas.drawPath(arrowPath, Paint()..color = Colors.blue..style = PaintingStyle.fill);
          
          canvas.restore();
        }
      }
    }
  }

  void _drawPOI(Canvas canvas, double x, double y, IconData icon) {
    final paint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(x, y), 12, paint);
    canvas.drawCircle(Offset(x, y), 12, Paint()..color = Colors.grey.withValues(alpha: 0.5)..style = PaintingStyle.stroke..strokeWidth = 1);
    
    final textPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 14,
          fontFamily: icon.fontFamily,
          color: Colors.orange,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(x - 7, y - 7));
  }

  @override
  bool shouldRepaint(covariant RoutePainter oldDelegate) => oldDelegate.progress != progress;
}
