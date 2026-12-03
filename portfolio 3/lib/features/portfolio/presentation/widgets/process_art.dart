import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class ProcessArt extends StatelessWidget {
  const ProcessArt(this.step, {super.key});

  final int step;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AspectRatio(
      aspectRatio: 300 / 190,
      child: FittedBox(
        child: MediaQuery.withNoTextScaling(
          child: Container(
            width: 300,
            height: 190,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: step == 2
                  ? const Color(0xFFE6E9F6)
                  : const Color(0xFF3F3F42),
              borderRadius: BorderRadius.circular(18),
            ),
            child: switch (step) {
              0 => _call(),
              1 => _wireframes(),
              _ => _launch(),
            },
          ),
        ),
      ),
    ),
  );

  Widget _call() {
    Widget tile(String name, Widget face) => Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF5A5A5F),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            face,
            const SizedBox(height: 8),
            Text(name, style: AppText.body(11, color: AppColors.white)),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                tile(
                  'Me',
                  const CircleAvatar(
                    radius: 32,
                    backgroundImage: AssetImage('assets/images/avatar.webp'),
                  ),
                ),
                const SizedBox(width: 6),
                tile(
                  'You',
                  const CircleAvatar(
                    radius: 32,
                    backgroundColor: Color(0xFF77777D),
                    child: Icon(
                      Icons.person_rounded,
                      size: 36,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (icon, color) in const [
                (Icons.mic_rounded, Color(0xFF66666B)),
                (Icons.videocam_rounded, Color(0xFF66666B)),
                (Icons.screen_share_rounded, Color(0xFF66666B)),
                (Icons.call_end_rounded, AppColors.orange),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: color,
                    child: Icon(icon, size: 15, color: AppColors.white),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _wireframes() {
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFC9C9CE),
        borderRadius: BorderRadius.circular(2),
      ),
    );
    Widget screen(int i) => Container(
      width: 46,
      height: 78,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        children: [
          bar(22, 3),
          if (i.isEven) bar(36, 26) else ...[bar(36, 8), bar(36, 8)],
          bar(36, 5),
          bar(28, 5),
          const Spacer(),
          bar(36, 7),
        ],
      ),
    );
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var row = 0; row < 2; row++)
          Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 5; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: screen(i + row),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _launch() => Stack(
    alignment: Alignment.center,
    children: [
      for (final (dx, angle, height, i) in const [
        (-82.0, -0.13, 144.0, 1),
        (82.0, 0.13, 144.0, 3),
        (0.0, 0.0, 170.0, 2),
      ])
        Transform.translate(
          offset: Offset(dx, 0),
          child: Transform.rotate(
            angle: angle,
            child: Container(
              height: height,
              width: height * 0.47,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: const Color(0xFF111113),
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 14,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.asset(
                  'assets/products/book_lounge_$i.webp',
                  fit: BoxFit.cover,
                  cacheWidth: 260,
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
