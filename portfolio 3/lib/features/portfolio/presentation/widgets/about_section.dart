import 'package:flutter/material.dart';

import '../../../../core/config/site_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ui.dart';
import 'social_links.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final size = context.isMobile ? 36.0 : 48.0;
    final strong = AppText.body(
      18,
      color: AppColors.ink,
      weight: FontWeight.w700,
    );

    final story = Reveal(
      delay: 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Years of experience taught me to make product decisions before '
            'writing code.',
            style: strong,
          ),
          const SizedBox(height: 18),
          Text(
            'I turn early-stage ideas into dependable iOS & Android '
            'products — clear to use, practical to build & ready to launch.',
            style: AppText.body(18),
          ),
          const SizedBox(height: 18),
          Text('Good work is quiet. Bad work is loud.', style: strong),
          const SizedBox(height: 18),
          Text(
            'That means owning the technical details and refining them until '
            'the product feels simple, reliable, and out of the user\'s way.',
            style: AppText.body(18),
          ),
        ],
      ),
    );

    const photo = Reveal(child: _PhotoCard());

    return Framed(
      child: Section(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Reveal(
              child: Semantics(
                header: true,
                child: Text.rich(
                  const TextSpan(
                    children: [
                      TextSpan(
                        text: 'Product thinking,\n',
                        style: TextStyle(
                          color: Color(0xFF98989D),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      TextSpan(text: 'built into every app.'),
                    ],
                  ),
                  style: AppText.display(size),
                ),
              ),
            ),
            const SizedBox(height: 64),
            if (context.isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 380),
                        child: photo,
                      ),
                    ),
                  ),
                  const SizedBox(width: 96),
                  Expanded(child: story),
                ],
              )
            else ...[
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: photo,
                ),
              ),
              const SizedBox(height: 40),
              story,
            ],
          ],
        ),
      ),
    );
  }
}

class _PhotoCard extends StatefulWidget {
  const _PhotoCard();

  @override
  State<_PhotoCard> createState() => _PhotoCardState();
}

class _PhotoCardState extends State<_PhotoCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 20, 12, 12),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.ink),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4F4F52),
                      offset: _hover
                          ? const Offset(16, 16)
                          : const Offset(12, 12),
                    ),
                  ],
                ),
                child: AspectRatio(
                  aspectRatio: 900 / 773,
                  child: ColorFiltered(
                    colorFilter: const ColorFilter.mode(
                      Colors.grey,
                      BlendMode.saturation,
                    ),
                    child: Image.asset(
                      'assets/images/about.webp',
                      fit: BoxFit.cover,
                      width: double.infinity,
                      filterQuality: FilterQuality.medium,
                      semanticLabel: 'Portrait of ${SiteConfig.name}',
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -20,
                left: 28,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    border: Border.all(color: AppColors.ink, width: 2),
                    boxShadow: const [
                      BoxShadow(color: Color(0xFF6F6F72), offset: Offset(4, 4)),
                    ],
                  ),
                  child: Text(
                    'Swift  +  Flutter',
                    style: AppText.body(
                      13,
                      color: AppColors.ink,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const Positioned(
                right: 12,
                bottom: 12,
                child: SocialLinks(
                  circles: true,
                  only: {'Instagram', 'Facebook', 'LinkedIn'},
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 20),
      Text(
        SiteConfig.name,
        style: AppText.body(19, color: AppColors.ink, weight: FontWeight.w700),
      ),
      Text(
        '${SiteConfig.role}  →  iOS & Android',
        style: AppText.body(15, weight: FontWeight.w600),
      ),
    ],
  );
}