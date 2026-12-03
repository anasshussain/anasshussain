import 'package:flutter/material.dart';

import '../../../../core/config/site_config.dart';
import '../../../../core/platform/web_bridge.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ui.dart';

class IntroLoader extends StatefulWidget {
  const IntroLoader({super.key, required this.child});

  final Widget child;

  @override
  State<IntroLoader> createState() => _IntroLoaderState();
}

class _IntroLoaderState extends State<IntroLoader>
    with TickerProviderStateMixin {
  late final _count = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  );
  late final _exit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );
  bool _started = false;
  bool _revealed = false;
  bool _finished = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _run();
    }
  }

  Future<void> _run() async {
    final quick = context.reduceMotion;
    final assets = Future.wait([
      for (final path in const [
        'assets/images/avatar.webp',
        'assets/images/about.webp',
        'assets/images/noise.png',
        'assets/products/book_lounge_2.webp',
      ])
        precacheImage(AssetImage(path), context, onError: (_, __) {}),
    ]).timeout(const Duration(seconds: 6), onTimeout: () => const []);

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => WebBridge.removeSplash(),
    );
    if (!quick) {
      await _count.animateTo(0.9, curve: Curves.easeInOutCubic);
    }
    await assets;
    if (!mounted) return;
    if (!quick) {
      await _count.animateTo(
        1,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    }
    if (!mounted) return;
    setState(() => _revealed = true);
    if (!quick) await _exit.forward();
    if (mounted) setState(() => _finished = true);
  }

  @override
  void dispose() {
    _count.dispose();
    _exit.dispose();
    super.dispose();
  }

  Widget _half(bool top, Size screen) => Positioned(
    top: top ? 0 : null,
    bottom: top ? null : 0,
    left: 0,
    right: 0,
    child: AnimatedBuilder(
      animation: _exit,
      builder: (_, child) {
        final open = Curves.easeInOutCubic.transform(_exit.value);
        return ClipRect(
          child: Align(
            alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
            heightFactor: (1 - open) / 2,
            child: child,
          ),
        );
      },
      child: SizedBox(
        width: screen.width,
        height: screen.height,
        child: Material(
          color: AppColors.paper,
          child: Center(
            child: AnimatedBuilder(
              animation: Listenable.merge([_count, _exit]),
              builder: (context, _) => Opacity(
                opacity: (1 - _exit.value * 3).clamp(0.0, 1.0),
                child: _counter(context, _count.value),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_revealed) widget.child,
        if (!_finished) ...[_half(true, screen), _half(false, screen)],
      ],
    );
  }

  Widget _counter(BuildContext context, double value) {
    final size = context.isMobile ? 108.0 : 144.0;
    TextStyle condensed(double s, Color color, FontWeight weight) => TextStyle(
      fontFamily: AppText.condensed,
      fontSize: s,
      height: 1,
      color: color,
      fontWeight: weight,
    );
    return Semantics(
      label: 'Loading',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (_, v, child) => Opacity(
              opacity: v,
              child: Transform.translate(
                offset: Offset(0, 14 * (1 - v)),
                child: child,
              ),
            ),
            child: Text(
              SiteConfig.initials,
              style: condensed(
                context.isMobile ? 64 : 84,
                AppColors.ink,
                FontWeight.w700,
              ).copyWith(letterSpacing: 6),
            ),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${(value * 100).round()}',
                style: condensed(
                  size,
                  AppColors.ink,
                  FontWeight.w700,
                ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
              Text(
                '%',
                style: condensed(
                  size * 0.42,
                  const Color(0xFF9B9BA0),
                  FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 34),
          SizedBox(
            width: context.isMobile ? 220 : 284,
            child: LinearProgressIndicator(
              value: value,
              minHeight: 2,
              color: AppColors.ink,
              backgroundColor: const Color(0x1F000000),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'SHAPING YOUR FIRST IMPRESSION',
            style: condensed(
              15,
              AppColors.ink,
              FontWeight.w500,
            ).copyWith(letterSpacing: 3.6),
          ),
        ],
      ),
    );
  }
}
