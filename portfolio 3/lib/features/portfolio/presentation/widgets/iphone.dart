import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class IPhone extends StatelessWidget {
  const IPhone({super.key, required this.child});

  static const size = Size(296, 610);
  static const screenSize = Size(276, 590);

  final Widget child;

  @override
  Widget build(BuildContext context) => FittedBox(
    child: SizedBox.fromSize(
      size: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Side buttons.
          for (final (left, top, height) in const [
            (true, 110.0, 30.0),
            (true, 158.0, 54.0),
            (true, 222.0, 54.0),
            (false, 176.0, 82.0),
          ])
            Positioned(
              left: left ? -3 : null,
              right: left ? null : -3,
              top: top,
              child: Container(
                width: 5,
                height: height,
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2D),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF08080A),
                borderRadius: BorderRadius.circular(52),
                border: Border.all(color: const Color(0xFF3A3A3E), width: 3),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(43),
                  child: MediaQuery.withNoTextScaling(child: child),
                ),
              ),
            ),
          ),
          // Home indicator.
          Positioned(
            bottom: 16,
            left: 98,
            right: 98,
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0x80808088),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class PhoneScreen extends StatelessWidget {
  const PhoneScreen({
    super.key,
    required this.background,
    required this.child,
    this.darkText = false,
  });

  final Color background;
  final bool darkText;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final fg = darkText ? AppColors.ink : AppColors.white;
    return SizedBox.fromSize(
      size: IPhone.screenSize,
      child: ColoredBox(
        color: background,
        child: Stack(
          children: [
            Positioned.fill(
              top: 48,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                child: child,
              ),
            ),
            Positioned(
              top: 16,
              left: 24,
              child: Text(
                '9:41',
                style: AppText.body(
                  12,
                  color: fg,
                  weight: FontWeight.w600,
                ).copyWith(height: 1.2),
              ),
            ),
            Positioned(
              top: 10,
              left: 92,
              right: 92,
              child: Container(
                height: 27,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            Positioned(
              top: 16,
              right: 20,
              child: Row(
                children: [
                  Icon(Icons.signal_cellular_alt_rounded, size: 13, color: fg),
                  const SizedBox(width: 3),
                  Icon(Icons.battery_full_rounded, size: 14, color: fg),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ScreenshotScreen extends StatelessWidget {
  const ScreenshotScreen(this.asset, {super.key, required this.label});

  final String asset;
  final String label;

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(
    size: IPhone.screenSize,
    child: Image.asset(
      asset,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      filterQuality: FilterQuality.medium,
      semanticLabel: label,
    ),
  );
}
