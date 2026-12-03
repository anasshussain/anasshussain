import 'package:flutter/material.dart';
import '../../../../core/config/site_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ui.dart';

typedef NavStyle = ({bool compact, bool dark});

class NavBar extends StatelessWidget {
  const NavBar({
    super.key,
    required this.style,
    required this.links,
    required this.onHome,
    required this.onStart,
    required this.onExpand,
  });

  final NavStyle style;
  final Map<String, VoidCallback> links;
  final VoidCallback onHome;
  final VoidCallback onStart;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final fg = style.dark ? AppColors.white : AppColors.ink;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.1,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 16, 10, 0),
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: 1,
            child: Glass(
              radius: 40,
              padding: const EdgeInsets.all(7),
              tint: style.dark
                  ? const Color(0xB82A2A2E)
                  : const Color(0xD9FFFFFF),
              border: style.dark
                  ? const Color(0x33FFFFFF)
                  : const Color(0x1A000000),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                transitionBuilder: (child, animation) =>
                    FadeTransition(opacity: animation, child: child),
                layoutBuilder: (current, previous) =>
                    current ?? const SizedBox.shrink(),
                child: KeyedSubtree(
                  key: ValueKey(style.compact),
                  child: style.compact ? _small(fg) : _full(context, fg),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatar() => const CircleAvatar(
    radius: 20,
    backgroundImage: AssetImage('assets/images/avatar.webp'),
  );

  Widget _small(Color fg) => Pressable(
    label: 'Open menu',
    onTap: onExpand,
    builder: (_, __) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _avatar(),
        const SizedBox(width: 10),
        Text(
          SiteConfig.name.split(' ').first,
          style: AppText.body(14, color: fg, weight: FontWeight.w700),
        ),
        const SizedBox(width: 14),
      ],
    ),
  );

  Widget _full(BuildContext context, Color fg) {
    final mobile = context.isMobile;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Pressable(
          label: 'Back to top',
          onTap: onHome,
          builder: (_, __) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _avatar(),
              const SizedBox(width: 10),
              Text(
                SiteConfig.initials,
                style: AppText.body(15, color: fg, weight: FontWeight.w700),
              ),
            ],
          ),
        ),
        SizedBox(width: mobile ? 12 : 22),
        if (!mobile) ...[
          for (final link in links.entries)
            Pressable(
              onTap: link.value,
              builder: (_, active) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 160),
                  opacity: active ? 0.55 : 1,
                  child: Text(
                    link.key,
                    style: AppText.body(15, color: fg, weight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          const SizedBox(width: 12),
        ],
        PillButton(
          'Get Started',
          onTap: onStart,
          compact: true,
          arrow: false,
          radius: 30,
          shadow: false,
          light: style.dark,
        ),
        if (mobile)
          PopupMenuButton<VoidCallback>(
            tooltip: 'Menu',
            icon: Icon(Icons.menu_rounded, color: fg),
            color: AppColors.white,
            onSelected: (go) => go(),
            itemBuilder: (_) => [
              for (final link in links.entries)
                PopupMenuItem(value: link.value, child: Text(link.key)),
            ],
          ),
      ],
    );
  }
}