import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../../../core/widgets/ui.dart';

class CableBackground extends StatefulWidget {
  const CableBackground({super.key, required this.child});

  final Widget child;

  @override
  State<CableBackground> createState() => _CableBackgroundState();
}

class _CableBackgroundState extends State<CableBackground>
    with SingleTickerProviderStateMixin {
  late final _flow = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );
  final _cache = _CableCache();
  bool _visible = false;

  void _sync() {
    if (_visible && !context.reduceMotion) {
      if (!_flow.isAnimating) _flow.repeat();
    } else {
      _flow.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void dispose() {
    _flow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ViewportWatcher(
    onChange: (visible) {
      _visible = visible;
      _sync();
    },
    child: Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: ClipRect(
              child: CustomPaint(painter: _CablePainter(_flow, _cache)),
            ),
          ),
        ),
        widget.child,
      ],
    ),
  );
}

class _CableCache {
  Size? size;
  List<(Path, ui.PathMetric)> cables = const [];

  void update(Size next) {
    if (next == size) return;
    size = next;
    final w = next.width;
    final count = w < 700 ? 5 : 9;
    final hubY = math.min(300.0, next.height * 0.28);
    cables = [
      for (final side in const [-1, 1])
        for (var i = 0; i < count; i++)
          () {
            final t = i / (count - 1);
            final startX = side < 0 ? -20.0 : w + 20;
            final startY = 20 + t * 620;
            final endX = w / 2 + side * 6;
            final endY = hubY + (t - 0.5) * 36;
            final path = Path()
              ..moveTo(startX, startY)
              ..cubicTo(
                startX - side * w * 0.26,
                startY,
                endX + side * w * 0.22,
                endY,
                endX,
                endY,
              );
            return (path, path.computeMetrics().first);
          }(),
    ];
  }
}

class _CablePainter extends CustomPainter {
  _CablePainter(this.flow, this.cache) : super(repaint: flow);

  final Animation<double> flow;
  final _CableCache cache;

  @override
  void paint(Canvas canvas, Size size) {
    cache.update(size);
    final wire = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x1AFFFFFF);
    final pulse = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final head = Paint();

    for (var i = 0; i < cache.cables.length; i++) {
      final (path, metric) = cache.cables[i];
      canvas.drawPath(path, wire);

      // Whole-number speeds keep the 12 s loop seamless.
      final speed = 1 + i % 3;
      final t = (flow.value * speed + i * 0.137) % 1;
      final headAt = metric.length * t;
      final fade = math.sin(t * math.pi);

      // Layered strokes make a glow without an expensive blur.
      for (final (length, width, alpha) in const [
        (110.0, 1.0, 0.18),
        (60.0, 1.4, 0.40),
        (24.0, 2.0, 0.85),
      ]) {
        pulse
          ..strokeWidth = width
          ..color = Color.fromRGBO(255, 255, 255, alpha * fade);
        canvas.drawPath(
          metric.extractPath(math.max(0, headAt - length), headAt),
          pulse,
        );
      }
      final point = metric.getTangentForOffset(headAt)?.position;
      if (point != null) {
        head.color = Color.fromRGBO(255, 255, 255, 0.12 * fade);
        canvas.drawCircle(point, 6, head);
        head.color = Color.fromRGBO(255, 255, 255, fade);
        canvas.drawCircle(point, 1.8, head);
      }
    }
  }

  @override
  bool shouldRepaint(_CablePainter oldDelegate) => false;
}