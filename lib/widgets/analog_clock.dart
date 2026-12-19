import 'dart:math';

import 'package:flutter/material.dart';

class AnalogClock extends StatefulWidget {
  final DateTime time;
  final double size;

  const AnalogClock({super.key, required this.time, this.size = 220});

  @override
  State<AnalogClock> createState() => _AnalogClockState();
}

class _AnalogClockState extends State<AnalogClock> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: false);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Transform.rotate(
            angle: -pi / 2,
            child: CustomPaint(
              painter: _ClockPainter(widget.time),
              size: Size.square(widget.size),
            ),
          ),
        );
      },
    );
  }
}

class _ClockPainter extends CustomPainter {
  final DateTime time;

  _ClockPainter(this.time);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;

    final circlePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.white.withOpacity(0.25);
    canvas.drawCircle(center, radius, circlePaint);

    for (int i = 0; i < 12; i++) {
      final angle = i * pi / 6 - pi / 2;
      final outer = center + Offset(cos(angle) * radius, sin(angle) * radius);
      final inner = center + Offset(cos(angle) * (radius - 16), sin(angle) * (radius - 16));
      canvas.drawLine(
        inner,
        outer,
        Paint()
          ..color = Colors.white.withOpacity(0.55)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }

    for (int i = 0; i < 60; i++) {
      if (i % 5 == 0) continue;
      final angle = i * pi / 30 - pi / 2;
      final outer = center + Offset(cos(angle) * radius, sin(angle) * radius);
      final inner = center + Offset(cos(angle) * (radius - 8), sin(angle) * (radius - 8));
      canvas.drawLine(
        inner,
        outer,
        Paint()
          ..color = Colors.white.withOpacity(0.18)
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.round,
      );
    }

    final hourAngle = ((time.hour % 12) + time.minute / 60) * pi / 6 - pi / 2;
    final minuteAngle = (time.minute + time.second / 60) * pi / 30 - pi / 2;
    final secondAngle = time.second * pi / 30 - pi / 2;

    _drawHand(canvas, center, hourAngle, radius * 0.45, 7, Colors.white);
    _drawHand(canvas, center, minuteAngle, radius * 0.7, 4, Colors.white.withOpacity(0.9));
    _drawHand(canvas, center, secondAngle, radius * 0.82, 2, Colors.indigoAccent);

    canvas.drawCircle(
      center,
      7,
      Paint()..color = Colors.white,
    );
  }

  void _drawHand(
    Canvas canvas,
    Offset center,
    double angle,
    double length,
    double width,
    Color color,
  ) {
    final end = Offset(center.dx + cos(angle) * length, center.dy + sin(angle) * length);
    canvas.drawLine(
      center,
      end,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ClockPainter old) => old.time != time;
}