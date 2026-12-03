import 'package:flutter/material.dart';
import '../../../../core/config/site_config.dart';
import '../../../../core/platform/web_bridge.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ui.dart';
import 'connect_button.dart';
import 'doodles.dart';
import 'social_links.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key, required this.onConnect});

  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) => Section(
    vertical: 56,
    child: Column(
      children: [
        DoodleBackdrop(
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: context.isMobile ? 64 : 140,
            ),
            child: Column(
              children: [
                Reveal(
                  child: Transform.rotate(
                    angle: -0.045,
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Have a project in mind?\n'
                        'Let\'s build it together.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppText.condensed,
                          fontWeight: FontWeight.w500,
                          fontSize: context.isMobile ? 34 : 54,
                          height: 1.05,
                          color: const Color(0xFF85827A),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 56),
                Reveal(delay: 120, child: ConnectButton(onTap: onConnect)),
              ],
            ),
          ),
        ),
        const Reveal(child: _FooterBar()),
        const SizedBox(height: 28),
        Text(
          '© ${DateTime.now().year} ${SiteConfig.name}',
          style: AppText.body(13),
        ),
      ],
    ),
  );
}

class _FooterBar extends StatelessWidget {
  const _FooterBar();

  @override
  Widget build(BuildContext context) {
    const hasEmail = SiteConfig.email != '';
    final email = Pressable(
      label: hasEmail ? 'Email ${SiteConfig.email}' : null,
      onTap: hasEmail
          ? () => WebBridge.open('mailto:${SiteConfig.email}')
          : null,
      builder: (_, active) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedRotation(
            turns: active ? -0.12 : -0.07,
            duration: const Duration(milliseconds: 220),
            child: const Icon(Icons.send_outlined, color: AppColors.ink),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              hasEmail ? SiteConfig.email : 'anasshussain08@example.com',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(
                context.isMobile ? 16 : 22,
                color: hasEmail ? AppColors.ink : AppColors.muted,
              ),
            ),
          ),
        ],
      ),
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.line),
      ),
      child: context.isDesktop
          ? Row(
              children: [
                Expanded(
                  child: Align(alignment: Alignment.centerLeft, child: email),
                ),
                const SocialLinks(),
              ],
            )
          : Column(
              children: [
                email,
                const SizedBox(height: 20),
                const SocialLinks(),
              ],
            ),
    );
  }
}
