import 'package:flutter/material.dart';

import '../../../../core/config/site_config.dart';
import '../../../../core/platform/web_bridge.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ui.dart';

class SocialLinks extends StatelessWidget {
  const SocialLinks({super.key, this.circles = false, this.only});

  final Set<String>? only;

  final bool circles;

  static const _items = [
    (
      'X',
      IconData(0xe61b, fontFamily: 'Brands'),
      SiteConfig.xUrl,
      [Color(0xFF3A3A3D), Color(0xFF161618)],
    ),
    (
      'Instagram',
      IconData(0xf16d, fontFamily: 'Brands'),
      SiteConfig.instagramUrl,
      [Color(0xFF5B4FD9), Color(0xFFD62976), Color(0xFFFEC053)],
    ),
    (
      'LinkedIn',
      IconData(0xf0e1, fontFamily: 'Brands'),
      SiteConfig.linkedInUrl,
      [Color(0xFF3F86E0), Color(0xFF1757B8)],
    ),
    (
      'Facebook',
      IconData(0xf09a, fontFamily: 'Brands'),
      SiteConfig.facebookUrl,
      [Color(0xFF3D8BF2), Color(0xFF1566D6)],
    ),
    (
      'GitHub',
      IconData(0xf09b, fontFamily: 'Brands'),
      SiteConfig.githubUrl,
      [Color(0xFF3A3A3D), Color(0xFF161618)],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final side = circles ? 34.0 : 50.0;
    return Wrap(
      spacing: circles ? 8 : 12,
      runSpacing: 8,
      children: [
        for (final (label, icon, url, colors) in _items)
          if (only == null || only!.contains(label))
            Tooltip(
              message: url.isEmpty ? '$label (add your link)' : label,
              child: Pressable(
                label: label,
                onTap: url.isEmpty ? null : () => WebBridge.open(url),
                builder: (_, active) => Opacity(
                  opacity: url.isEmpty ? 0.45 : 1,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: side,
                    height: side,
                    alignment: Alignment.center,
                    transform: Matrix4.translationValues(0, active ? -4 : 0, 0),
                    decoration: BoxDecoration(
                      shape: circles ? BoxShape.circle : BoxShape.rectangle,
                      borderRadius: circles ? null : BorderRadius.circular(14),
                      color: circles ? const Color(0xE6101012) : null,
                      gradient: circles
                          ? null
                          : LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: colors,
                            ),
                    ),
                    child: Icon(
                      icon,
                      size: circles ? 15 : 22,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}