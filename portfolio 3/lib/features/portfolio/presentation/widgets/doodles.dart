import 'package:flutter/material.dart';
import '../../../../core/widgets/ui.dart';

class DoodleBackdrop extends StatefulWidget {
  const DoodleBackdrop({super.key, required this.child});

  final Widget child;

  @override
  State<DoodleBackdrop> createState() => _DoodleBackdropState();
}

class _DoodleBackdropState extends State<DoodleBackdrop>
    with SingleTickerProviderStateMixin {
  late final _draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ViewportWatcher(
    onChange: (visible) {
      if (!visible) return;
      context.reduceMotion ? _draw.value = 1 : _draw.forward();
    },
    child: CustomPaint(
      painter: context.isDesktop ? _DoodlePainter(_draw) : null,
      child: SizedBox(width: double.infinity, child: widget.child),
    ),
  );
}

class _DoodlePainter extends CustomPainter {
  _DoodlePainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4.5
      ..color = const Color(0xFF26261A);
    final t = Curves.easeInOut.transform(progress.value);
    final w = size.width, h = size.height;

    // A loop with an arrow on the left.
    final loop = Path()
      ..moveTo(w * 0.04, h * 0.34)
      ..cubicTo(w * 0.17, h * 0.18, w * 0.18, h * 0.50, w * 0.11, h * 0.48)
      ..cubicTo(w * 0.06, h * 0.46, w * 0.09, h * 0.32, w * 0.18, h * 0.45);
    final arrow = Path()
      ..moveTo(w * 0.155, h * 0.455)
      ..lineTo(w * 0.18, h * 0.45)
      ..lineTo(w * 0.178, h * 0.405);
    // Three spark strokes, lower right.
    final sparks = [
      for (final (x, y, dx, dy) in const [
        (0.86, 0.70, 0.035, -0.075),
        (0.89, 0.76, 0.07, -0.035),
        (0.885, 0.84, 0.07, 0.02),
      ])
        Path()
          ..moveTo(w * x, h * y)
          ..quadraticBezierTo(
            w * (x + dx * 0.5),
            h * (y + dy * 0.8),
            w * (x + dx),
            h * (y + dy),
          ),
    ];
    final wave = Path()..moveTo(w * 0.76, h * 0.90);
    for (var i = 0; i < 4; i++) {
      wave.relativeQuadraticBezierTo(
        w * 0.012,
        i.isEven ? -26 : 26,
        w * 0.026,
        0,
      );
    }

    for (final path in [loop, arrow, ...sparks, wave]) {
      for (final metric in path.computeMetrics()) {
        canvas.drawPath(metric.extractPath(0, metric.length * t), pen);
      }
    }
  }

  @override
  bool shouldRepaint(_DoodlePainter oldDelegate) => false;
}