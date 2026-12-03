import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ui.dart';
import '../../data/portfolio_content.dart';
import 'process_art.dart';

class ProcessSection extends StatelessWidget {
  const ProcessSection({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final cards = [
      for (var i = 0; i < PortfolioContent.steps.length; i++)
        Reveal(delay: i * 130, child: _card(i)),
    ];
    return Framed(
      child: Section(
        child: Column(
          children: [
            const SectionHeading(
              eyebrow: 'Process',
              title: 'Idea to launch in weeks,\nNot months',
              subtitle: 'Three focused phases. No fluff, no delays.',
            ),
            const SizedBox(height: 64),
            if (context.isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    if (i > 0) const SizedBox(width: 24),
                    Expanded(child: cards[i]),
                  ],
                ],
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  children: [
                    for (final card in cards)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 32),
                        child: card,
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 56),
            Text(
              'Ready to bring your app idea to life?',
              textAlign: TextAlign.center,
              style: AppText.body(18),
            ),
            const SizedBox(height: 22),
            PillButton(
              'Start your Project',
              onTap: onStart,
              radius: 40,
              arrow: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(int i) {
    final step = PortfolioContent.steps[i];
    return Column(
      children: [
        _Lift(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.soft,
              borderRadius: BorderRadius.circular(22),
            ),
            child: ProcessArt(i),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Step ${i + 1}',
          style: AppText.body(
            14,
            color: AppColors.orange,
            weight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          step.title,
          textAlign: TextAlign.center,
          style: AppText.body(
            19,
            color: AppColors.ink,
            weight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Text(
            step.body,
            textAlign: TextAlign.center,
            style: AppText.body(15),
          ),
        ),
      ],
    );
  }
}

class _Lift extends StatefulWidget {
  const _Lift({required this.child});

  final Widget child;

  @override
  State<_Lift> createState() => _LiftState();
}

class _LiftState extends State<_Lift> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hover = true),
    onExit: (_) => setState(() => _hover = false),
    child: AnimatedSlide(
      offset: Offset(0, _hover ? -0.03 : 0),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}
