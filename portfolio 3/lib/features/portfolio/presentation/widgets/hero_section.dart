import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ui.dart';
import '../../data/portfolio_content.dart';
import 'phone_carousel.dart';
import 'iphone.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.onBook});

  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final wide = context.isDesktop;
    final screen = MediaQuery.sizeOf(context);
    final align = wide ? TextAlign.left : TextAlign.center;
    final size = (screen.width * (wide ? 0.052 : 0.1)).clamp(36.0, 68.0);
    final height = wide ? screen.height.clamp(660.0, 920.0) : null;

    final copy = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Reveal(
          child: Text(
            'MOBILE PRODUCT ENGINEERING  ·  IOS + ANDROID',
            textAlign: align,
            style: AppText.eyebrow().copyWith(letterSpacing: 1.8),
          ),
        ),
        const SizedBox(height: 28),
        Reveal(
          delay: 100,
          child: Semantics(
            header: true,
            child: Text.rich(
              const TextSpan(
                children: [
                  TextSpan(
                    text: 'I turn ',
                    style: TextStyle(fontWeight: FontWeight.w300),
                  ),
                  TextSpan(text: 'bold ideas\n'),
                  TextSpan(
                    text: 'into ',
                    style: TextStyle(
                      fontWeight: FontWeight.w300,
                      color: Color(0xFF7A7A80),
                    ),
                  ),
                  TextSpan(text: 'polished apps.'),
                ],
              ),
              textAlign: align,
              style: AppText.display(size).copyWith(height: 1.08),
            ),
          ),
        ),
        const SizedBox(height: 28),
        Reveal(
          delay: 200,
          child: Text(
            'From first sketch  →  launch, I handle the tech.',
            textAlign: align,
            style: AppText.body(18),
          ),
        ),
        const SizedBox(height: 40),
        Reveal(
          delay: 300,
          child: PillButton(
            'Book Discovery Call',
            onTap: onBook,
            color: AppColors.crimson,
            radius: 12,
          ),
        ),
      ],
    );

    final phone = Reveal(
      delay: 150,
      child: _FloatingPhone(height: wide ? math.min(520, height! - 220) : 500),
    );

    if (!wide) {
      return Section(
        vertical: 32,
        child: Padding(
          padding: const EdgeInsets.only(top: 96),
          child: Column(children: [copy, const SizedBox(height: 40), phone]),
        ),
      );
    }
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: Section(
              vertical: 0,
              child: Align(
                alignment: Alignment.center,
                child: Row(
                  children: [
                    Expanded(flex: 13, child: copy),
                    Expanded(flex: 7, child: Center(child: phone)),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(bottom: 24, left: 0, right: 0, child: _ScrollHint()),
        ],
      ),
    );
  }
}

/// Phone with a soft halo that tilts gently toward the pointer.
class _FloatingPhone extends StatefulWidget {
  const _FloatingPhone({required this.height});

  final double height;

  @override
  State<_FloatingPhone> createState() => _FloatingPhoneState();
}

class _FloatingPhoneState extends State<_FloatingPhone>
    with SingleTickerProviderStateMixin {
  late final _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );
  Offset _tilt = Offset.zero;

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  Widget _chip(String text, IconData icon) => Glass(
    radius: 22,
    lift: true,
    tint: const Color(0xCCFFFFFF),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.ink),
        const SizedBox(width: 8),
        Text(
          text,
          style: AppText.body(
            13,
            color: AppColors.ink,
            weight: FontWeight.w600,
          ).copyWith(height: 1.2),
        ),
      ],
    ),
  );

  /// Chips drift up and down, so the scene feels alive.
  Widget _drift(double phase, Widget child) => AnimatedBuilder(
    animation: _float,
    child: child,
    builder: (_, child) => Transform.translate(
      offset: Offset(0, math.sin((_float.value + phase) * 2 * math.pi) * 8),
      child: child,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final h = widget.height;
    return ViewportWatcher(
      onChange: (visible) {
        if (visible && !context.reduceMotion) {
          if (!_float.isAnimating) _float.repeat();
        } else {
          _float.stop();
        }
      },
      child: MouseRegion(
        onHover: (e) {
          final box = context.findRenderObject()! as RenderBox;
          final p = box.globalToLocal(e.position);
          setState(
            () => _tilt = Offset(
              p.dx / box.size.width - 0.5,
              p.dy / box.size.height - 0.5,
            ),
          );
        },
        onExit: (_) => setState(() => _tilt = Offset.zero),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Soft light pool + contact shadow. Gradients are far cheaper
            // than a huge blur.
            Positioned(
              left: -h * 0.5,
              right: -h * 0.5,
              top: -h * 0.12,
              bottom: -h * 0.1,
              child: const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        Color(0x24000000),
                        Color(0x0D000000),
                        Color(0x00000000),
                      ],
                      stops: [0, 0.5, 1],
                    ),
                  ),
                ),
              ),
            ),
            _drift(
              0,
              TweenAnimationBuilder<Offset>(
                tween: Tween(end: _tilt),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                builder: (_, tilt, child) => Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(tilt.dx * 0.22)
                    ..rotateX(-tilt.dy * 0.14),
                  child: child,
                ),
                child: PhoneCarousel(
                  height: h,
                  screens: [
                    for (final (path, label) in PortfolioContent.heroScreens)
                      ScreenshotScreen(path, label: label),
                  ],
                ),
              ),
            ),
            if (context.width >= 560) ...[
              Positioned(
                left: -h * 0.16,
                top: h * 0.2,
                child: _drift(0.33, _chip('Swift', Icons.apple_rounded)),
              ),
              Positioned(
                right: -h * 0.2,
                top: h * 0.46,
                child: _drift(0.66, _chip('Flutter', Icons.bolt_rounded)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ScrollHint extends StatefulWidget {
  const _ScrollHint();

  @override
  State<_ScrollHint> createState() => _ScrollHintState();
}

class _ScrollHintState extends State<_ScrollHint>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  bool _visible = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ViewportWatcher(
    onChange: (visible) {
      _visible = visible;
      _visible && !context.reduceMotion ? _c.repeat() : _c.stop();
    },
    child: Center(
      child: ExcludeSemantics(
        child: Container(
          width: 24,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0x40000000), width: 2),
          ),
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, child) => Align(
                alignment: Alignment(
                  0,
                  -0.6 + 1.2 * Curves.easeInOut.transform(_c.value),
                ),
                child: child,
              ),
              child: const CircleAvatar(
                radius: 3,
                backgroundColor: AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}