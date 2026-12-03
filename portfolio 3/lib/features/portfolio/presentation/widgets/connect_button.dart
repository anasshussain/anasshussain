import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ui.dart';

class ConnectButton extends StatefulWidget {
  const ConnectButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  State<ConnectButton> createState() => _ConnectButtonState();
}

class _ConnectButtonState extends State<ConnectButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => setState(() => _down = true),
    onPointerUp: (_) => setState(() => _down = false),
    onPointerCancel: (_) => setState(() => _down = false),
    child: Pressable(
      label: 'Connect',
      onTap: widget.onTap,
      builder: (_, active) => AnimatedRotation(
        turns: active ? -0.001 : -0.007,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutBack,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: MediaQuery.withNoTextScaling(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 130),
              width: 540,
              height: 158,
              margin: EdgeInsets.only(
                top: _down ? 10 : 0,
                bottom: _down ? 4 : 14,
              ),
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.yellow,
                borderRadius: BorderRadius.circular(90),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFB39B14),
                    offset: Offset(0, _down ? 3 : 13),
                  ),
                  BoxShadow(
                    color: AppColors.yellow.withValues(
                      alpha: active ? 0.75 : 0.45,
                    ),
                    blurRadius: active ? 90 : 60,
                    spreadRadius: active ? 12 : 4,
                  ),
                ],
              ),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(84),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF2E2A06), Color(0xFF121103)],
                  ),
                ),
                child: ExcludeSemantics(
                  child: Text(
                    'Connect',
                    style: AppText.display(
                      88,
                      color: AppColors.yellow,
                    ).copyWith(fontWeight: FontWeight.w400),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}