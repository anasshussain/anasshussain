import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ui.dart';
import '../../data/portfolio_content.dart';

class FaqSection extends StatefulWidget {
  const FaqSection({super.key});

  @override
  State<FaqSection> createState() => _FaqSectionState();
}

class _FaqSectionState extends State<FaqSection> {
  int? _open;

  @override
  Widget build(BuildContext context) => Framed(
    child: Section(
      child: Column(
        children: [
          const SectionHeading(eyebrow: 'FAQ', title: 'Still got questions?'),
          const SizedBox(height: 48),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                for (var i = 0; i < PortfolioContent.faqs.length; i++)
                  Reveal(child: _item(i)),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _item(int i) {
    final faq = PortfolioContent.faqs[i];
    final open = _open == i;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.soft,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              expanded: open,
              child: Pressable(
                onTap: () => setState(() => _open = open ? null : i),
                builder: (_, __) => Padding(
                  padding: const EdgeInsets.all(22),
                  child: Row(
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          open ? Icons.remove_rounded : Icons.add_rounded,
                          key: ValueKey(open),
                          color: AppColors.crimson,
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Text(
                          faq.question,
                          style: AppText.body(
                            16,
                            color: AppColors.ink,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: open
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(64, 0, 22, 22),
                      child: Text(faq.answer, style: AppText.body(15)),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}