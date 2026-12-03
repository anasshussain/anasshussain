import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

extension Responsive on BuildContext {
  double get width => MediaQuery.sizeOf(this).width;
  bool get isMobile => width < 700;
  bool get isDesktop => width >= 1040;
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
  double get gutter => isMobile ? 20 : 40;
}

class Section extends StatelessWidget {
  const Section({super.key, required this.child, this.vertical});

  final Widget child;
  final double? vertical;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: context.gutter,
      vertical: vertical ?? (context.isMobile ? 64 : 112),
    ),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1160),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 24,
    this.padding = EdgeInsets.zero,
    this.tint = const Color(0xB3FFFFFF),
    this.border = const Color(0x1F000000),
    this.lift = false,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color tint;
  final Color border;
  final bool lift;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final glass = ClipRRect(
      borderRadius: shape,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tint,
            borderRadius: shape,
            border: Border.all(color: border),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    if (!lift) return glass;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 24,
            offset: Offset(0, 10),
            blurStyle: BlurStyle.outer,
          ),
        ],
      ),
      child: glass,
    );
  }
}

class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.builder,
    required this.onTap,
    this.label,
    this.selected,
  });

  final Widget Function(BuildContext context, bool active) builder;
  final VoidCallback? onTap;
  final String? label;
  final bool? selected;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _hover = false;
  bool _focus = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.label,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (v) => setState(() => _hover = v),
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _down = true),
          onTapUp: (_) => setState(() => _down = false),
          onTapCancel: () => setState(() => _down = false),
          child: AnimatedScale(
            scale: _down ? 0.97 : 1,
            duration: const Duration(milliseconds: 120),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: _focus
                    ? Border.all(color: const Color(0xFF8A8A93), width: 2)
                    : null,
              ),
              child: widget.builder(context, enabled && (_hover || _focus)),
            ),
          ),
        ),
      ),
    );
  }
}

class PillButton extends StatelessWidget {
  const PillButton(
    this.text, {
    super.key,
    required this.onTap,
    this.light = false,
    this.compact = false,
    this.expand = false,
    this.busy = false,
    this.color,
    this.radius = 18,
    this.arrow = true,
    this.shadow = true,
  });

  /// Turn off on glass, to avoid a doubled edge.
  final bool shadow;

  /// Overrides the black/white background; text turns white.
  final Color? color;
  final double radius;
  final bool arrow;

  final String text;
  final VoidCallback? onTap;

  /// White button for dark surfaces.
  final bool light;
  final bool compact;
  final bool expand;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final fg = light && color == null ? AppColors.ink : AppColors.white;
    return Pressable(
      onTap: busy ? null : onTap,
      builder: (context, active) => AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        width: expand ? double.infinity : null,
        transform: Matrix4.translationValues(0, active ? -2 : 0, 0),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 18 : 28,
          vertical: compact ? 11 : 18,
        ),
        decoration: BoxDecoration(
          color: color ?? (light ? AppColors.white : AppColors.ink),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: !shadow
              ? null
              : [
                  BoxShadow(
                    color: Color(active ? 0x33000000 : 0x14000000),
                    blurRadius: active ? 24 : 12,
                    offset: Offset(0, active ? 12 : 6),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: AppText.body(
                  compact ? 14 : 16,
                  color: fg,
                  weight: FontWeight.w600,
                ).copyWith(height: 1.2),
              ),
            ),
            if (busy || arrow) const SizedBox(width: 10),
            if (busy)
              SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: fg),
              )
            else if (arrow)
              AnimatedRotation(
                turns: active ? 0.125 : 0,
                duration: const Duration(milliseconds: 220),
                child: Icon(
                  Icons.arrow_outward_rounded,
                  size: compact ? 16 : 18,
                  color: fg,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ViewportWatcher extends StatefulWidget {
  const ViewportWatcher({
    super.key,
    required this.child,
    required this.onChange,
  });

  final Widget child;
  final ValueChanged<bool> onChange;

  @override
  State<ViewportWatcher> createState() => _ViewportWatcherState();
}

class _ViewportWatcherState extends State<ViewportWatcher> {
  ScrollPosition? _position;
  bool? _visible;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.sizeOf(context); // re-check after a resize
    _position?.removeListener(_check);
    _position = Scrollable.maybeOf(context)?.position?..addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (!mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final visible =
        top < MediaQuery.sizeOf(context).height * 0.94 &&
        top + box.size.height > 0;
    if (visible != _visible) {
      _visible = visible;
      widget.onChange(visible);
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class Reveal extends StatefulWidget {
  const Reveal({super.key, required this.child, this.delay = 0});

  final Widget child;
  final int delay;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 700 + widget.delay),
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay / (700 + widget.delay),
      1,
      curve: Curves.easeOutCubic,
    ),
  );

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return widget.child;
    return ViewportWatcher(
      onChange: (visible) {
        if (visible) _controller.forward();
      },
      child: FadeTransition(
        opacity: _curve,
        child: AnimatedBuilder(
          animation: _curve,
          builder: (_, child) => Transform.translate(
            offset: Offset(0, 32 * (1 - _curve.value)),
            child: child,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.onDark = false,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final muted = onDark ? AppColors.nightMuted : AppColors.muted;
    return Reveal(
      child: Column(
        children: [
          Text(
            eyebrow.toUpperCase(),
            textAlign: TextAlign.center,
            style: AppText.eyebrow(color: muted),
          ),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppText.display(
                context.isMobile ? 36 : 56,
                color: onDark ? AppColors.white : AppColors.ink,
              ),
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 18),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: AppText.body(17, color: muted),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class Framed extends StatelessWidget {
  const Framed({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: context.isMobile ? null : const _FramePainter(),
    child: child,
  );
}

class _FramePainter extends CustomPainter {
  const _FramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()..color = AppColors.line;
    final inset = (size.width * 0.052).clamp(16.0, 96.0);
    for (final x in [inset, size.width - inset]) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    canvas.drawLine(
      Offset(0, size.height - 0.5),
      Offset(size.width, size.height - 0.5),
      line,
    );
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) => false;
}
