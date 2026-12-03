import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ui.dart';
import 'iphone.dart';

class PhoneCarousel extends StatefulWidget {
  const PhoneCarousel({
    super.key,
    required this.screens,
    required this.height,
    this.onDark = false,
  });

  final List<Widget> screens;
  final double height;
  final bool onDark;

  @override
  State<PhoneCarousel> createState() => _PhoneCarouselState();
}

class _PhoneCarouselState extends State<PhoneCarousel>
    with SingleTickerProviderStateMixin {
  late final _timer =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 3600),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _show((_index + 1) % widget.screens.length);
        }
      });
  int _index = 0;
  bool _visible = false;

  void _show(int index) {
    setState(() => _index = index);
    _timer.reset();
    _sync();
  }

  void _sync() {
    if (_visible && !context.reduceMotion && widget.screens.length > 1) {
      if (!_timer.isAnimating) _timer.forward();
    } else {
      _timer.stop();
    }
  }

  @override
  void dispose() {
    _timer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.onDark ? AppColors.white : AppColors.ink;
    return ViewportWatcher(
      onChange: (visible) {
        _visible = visible;
        _sync();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: widget.height,
            width: widget.height * IPhone.size.aspectRatio,
            child: RepaintBoundary(
              child: IPhone(
                child: ColoredBox(
                  color: Colors.black,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 700),
                    // Fade through black: out first, then in.
                    switchInCurve: const Interval(0.5, 1),
                    switchOutCurve: const Interval(0.5, 1),
                    child: KeyedSubtree(
                      key: ValueKey(_index),
                      child: widget.screens[_index],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (widget.screens.length > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < widget.screens.length; i++)
                  Pressable(
                    label: 'Show screen ${i + 1}',
                    selected: i == _index,
                    onTap: () => _show(i),
                    builder: (_, __) => Padding(
                      padding: const EdgeInsets.all(5),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: i == _index ? 22 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: i == _index ? on : on.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}