import 'package:flutter/material.dart';
import '../../../../core/platform/web_bridge.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ui.dart';
import '../../domain/entities.dart';
import 'iphone.dart';
import 'phone_carousel.dart';
import 'phone_screens.dart';
import 'product_logo.dart';

Future<void> showCaseStudy(BuildContext context, Product product) =>
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close case study',
      barrierColor: const Color(0xEB0B0E14),
      transitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (_, __, ___) => _CaseStudy(product),
      transitionBuilder: (_, animation, __, child) {
        final curve = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curve,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.05),
              end: Offset.zero,
            ).animate(curve),
            child: child,
          ),
        );
      },
    );

class _CaseStudy extends StatelessWidget {
  const _CaseStudy(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobile;
    final phone = PhoneCarousel(
      height: mobile ? 470 : 540,
      onDark: true,
      screens: [_Overview(product), ...screensFor(product)],
    );

    return SafeArea(
      child: Dialog(
        backgroundColor: const Color(0xFF17191D),
        insetPadding: EdgeInsets.all(mobile ? 10 : 32),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: const BorderSide(color: AppColors.nightLine),
        ),
        child: SizedBox(
          width: 980,
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  mobile ? 22 : 40,
                  64,
                  mobile ? 22 : 40,
                  40,
                ),
                child: LayoutBuilder(
                  builder: (context, box) => box.maxWidth >= 720
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: Center(child: phone)),
                            const SizedBox(width: 40),
                            Expanded(child: _details(context)),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(child: phone),
                            const SizedBox(height: 32),
                            _details(context),
                          ],
                        ),
                ),
              ),
              Positioned(
                top: 14,
                right: 14,
                child: IconButton.filledTonal(
                  tooltip: 'Close',
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFF2A2D33),
                    foregroundColor: AppColors.white,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Text(
      text,
      style: AppText.eyebrow(color: const Color(0xFF7E828C))
          .copyWith(fontSize: 11),
    ),
  );

  Widget _details(BuildContext context) {
    final p = product;
    final body = AppText.body(15, color: const Color(0xFFC3C6CD));
    const divider = Padding(
      padding: EdgeInsets.only(top: 24),
      child: Divider(height: 1, color: AppColors.nightLine),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.nightLine),
          ),
          child: Text(
            'CASE STUDY',
            style: AppText.eyebrow(color: AppColors.white)
                .copyWith(fontSize: 11),
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(
            p.name,
            style: AppText.display(36, color: AppColors.white),
          ),
        ),
        const SizedBox(height: 10),
        Text(p.tagline, style: AppText.body(17, color: AppColors.white)),
        divider,
        _label('THE PROBLEM'),
        Text(p.problem, style: body),
        _label('PRODUCT DECISION & SOLUTION'),
        Text(p.solution, style: body),
        _label('WHAT I BUILT'),
        for (final item in p.delivered)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 9, right: 12),
                  child: CircleAvatar(
                    radius: 3,
                    backgroundColor: Color(p.accent),
                  ),
                ),
                Expanded(child: Text(item, style: body)),
              ],
            ),
          ),
        _label('AT A GLANCE'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final fact in p.facts)
              Container(
                width: 118,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.nightLine),
                ),
                child: Column(
                  children: [
                    Text(
                      fact.value,
                      textAlign: TextAlign.center,
                      style: AppText.body(
                        16,
                        color: AppColors.white,
                        weight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      fact.label,
                      textAlign: TextAlign.center,
                      style: AppText.body(11, color: AppColors.nightMuted),
                    ),
                  ],
                ),
              ),
          ],
        ),
        divider,
        _label('TECHNICAL FOUNDATION'),
        Text(p.tech.join('  •  '), style: body),
        if (p.repoUrl.isNotEmpty) ...[
          const SizedBox(height: 24),
          PillButton(
            'View code on GitHub',
            onTap: () => WebBridge.open(p.repoUrl),
            compact: true,
            light: true,
            radius: 30,
          ),
        ],
      ],
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    TextStyle t(double size, Color color, [FontWeight? weight]) => AppText.body(
      size,
      color: color,
      weight: weight ?? FontWeight.w400,
    ).copyWith(height: 1.3);
    return PhoneScreen(
      background: const Color(0xFF0B0B0D),
      child: Column(
        children: [
          const SizedBox(height: 22),
          ProductLogo(product, size: 64),
          const SizedBox(height: 14),
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t(17, AppColors.white, FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            product.tagline,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: t(11, const Color(0xFF8A8A92)),
          ),
          const SizedBox(height: 20),
          for (final item in product.delivered)
            Container(
              height: 48,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF1B1B1F),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 3,
                    backgroundColor: Color(product.accent),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t(10.5, const Color(0xFFD0D0D6)),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final fact in product.facts)
                Expanded(
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          fact.value,
                          style: t(13, AppColors.white, FontWeight.w700),
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          fact.label,
                          style: t(9, const Color(0xFF75757D)),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}