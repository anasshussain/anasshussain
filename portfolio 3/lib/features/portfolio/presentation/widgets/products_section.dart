import 'package:flutter/material.dart';

import '../../../../core/platform/web_bridge.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ui.dart';
import '../../data/portfolio_content.dart';
import '../../domain/entities.dart';
import 'cable_background.dart';
import 'case_study.dart';
import 'product_logo.dart';

class ProductsSection extends StatelessWidget {
  const ProductsSection({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: Color(0xFF0E0E0F),
      image: DecorationImage(
        image: AssetImage('assets/images/noise.png'),
        repeat: ImageRepeat.repeat,
      ),
    ),
    child: CableBackground(
      child: Section(
        child: Column(
          children: [
            const SectionHeading(
              eyebrow: 'Work',
              title: 'Selected mobile products',
              subtitle:
                  'A selection of products I\'ve helped bring to '
                  'life across iOS and Android.',
              onDark: true,
            ),
            const SizedBox(height: 64),
            LayoutBuilder(
              builder: (context, box) {
                const gap = 22.0;
                final columns = box.maxWidth >= 1000
                    ? 3
                    : box.maxWidth >= 660
                    ? 2
                    : 1;
                final width = (box.maxWidth - gap * (columns - 1)) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final (i, product)
                        in PortfolioContent.products.indexed)
                      SizedBox(
                        width: width,
                        child: Reveal(
                          delay: (i % columns) * 110,
                          child: _ProductCard(product),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}

class _ProductCard extends StatefulWidget {
  const _ProductCard(this.product);

  final Product product;

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  /// Pointer position from -0.5 to 0.5, or null when not hovered.
  Offset? _pointer;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final accent = Color(p.accent);
    final hover = _pointer != null;
    // Grows with the visitor's text size so nothing gets clipped.
    final scale =
        MediaQuery.textScalerOf(context).scale(10).clamp(10.0, 16.0) / 10;

    return MouseRegion(
      onHover: (e) {
        final box = context.findRenderObject()! as RenderBox;
        final at = box.globalToLocal(e.position);
        setState(
          () => _pointer = Offset(
            at.dx / box.size.width - 0.5,
            at.dy / box.size.height - 0.5,
          ),
        );
      },
      onExit: (_) => setState(() => _pointer = null),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(end: _pointer ?? Offset.zero),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        builder: (_, tilt, child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(tilt.dx * 0.11)
            ..rotateX(-tilt.dy * 0.09),
          child: child,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          height: 412 * scale,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: hover
                  ? accent.withValues(alpha: 0.4)
                  : const Color(0x14FFFFFF),
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.alphaBlend(
                  accent.withValues(alpha: hover ? 0.26 : 0),
                  const Color(0xFF111112),
                ),
                const Color(0xFF111112),
              ],
              stops: const [0, 0.75],
            ),
          ),
          child: p.name.isEmpty ? _empty() : _filled(p, accent),
        ),
      ),
    );
  }

  Widget _empty() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const ProductLogo(Product()),
      const SizedBox(height: 28),
      for (final w in const [150.0, 220.0, 180.0])
        Container(
          width: w,
          height: 10,
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: const Color(0x12FFFFFF),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
    ],
  );

  Widget _filled(Product p, Color accent) {
    final onAccent =
        ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
        ? AppColors.white
        : AppColors.ink;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductLogo(p),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.display(
                      20,
                      color: AppColors.white,
                    ).copyWith(height: 1.2),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    p.tagline,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      13,
                      color: AppColors.nightMuted,
                    ).copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
        const Spacer(),
        Text(
          p.tech.join('  •  '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.body(12, color: const Color(0xFF7C7C84)),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final tag in p.tags) _Tag(tag)],
        ),
        const Spacer(),
        Row(
          children: [
            for (final (i, fact) in p.facts.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _FactTile(fact, accent)),
            ],
          ],
        ),
        const Spacer(),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: onAccent,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: p.hasCaseStudy
                    ? () => showCaseStudy(context, p)
                    : null,
                child: Text(
                  p.hasCaseStudy ? 'View Case Study' : 'Case study soon',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (p.repoUrl.isNotEmpty) ...[
              const SizedBox(width: 10),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.white,
                  backgroundColor: const Color(0x0FFFFFFF),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 18,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => WebBridge.open(p.repoUrl),
                child: const Text('Code'),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final color = switch (text) {
      'iOS' => const Color(0xFFA992E8),
      'Android' => const Color(0xFF45C37B),
      _ => const Color(0xFFB4B4BA),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text.toUpperCase(),
        style: AppText.eyebrow(color: color)
            .copyWith(fontSize: 10, letterSpacing: 0.8),
      ),
    );
  }
}

class _FactTile extends StatelessWidget {
  const _FactTile(this.fact, this.accent);

  final Fact fact;
  final Color accent;

  @override
  Widget build(BuildContext context) => Container(
    height: 72,
    padding: const EdgeInsets.symmetric(horizontal: 6),
    decoration: BoxDecoration(
      color: const Color(0x08FFFFFF),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0x0FFFFFFF)),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final (text, style) in [
          (
            fact.value,
            AppText.body(16, color: accent, weight: FontWeight.w700),
          ),
          (fact.label, AppText.body(11, color: const Color(0xFF85858D))),
        ])
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(text, style: style.copyWith(height: 1.35)),
            ),
          ),
      ],
    ),
  );
}