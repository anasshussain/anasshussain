import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/config/env.dart';
import '../../../core/config/site_config.dart';
import '../../../core/platform/web_bridge.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ui.dart';
import '../domain/booking.dart';
import '../domain/booking_message.dart';
import 'booking_controller.dart';
import 'formatting.dart';

class _Summary extends StatelessWidget {
  const _Summary(this.controller);

  final BookingController controller;

  @override
  Widget build(BuildContext context) {
    final b = controller.brief;
    final local = controller.slot!.toLocal();
    final rows = {
      'What': 'Project Discovery Call (30 min)',
      'When':
          '${longDate(local)}, ${local.year}\n'
          '${clock(local)} (${local.timeZoneName})',
      'Name': b.name.trim(),
      'Email': b.email.trim(),
      'Timeline': b.timeline!,
      'Budget': b.budget!,
      'Project': b.idea.trim(),
    };
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.field,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.nightLine),
      ),
      child: Column(
        children: [
          for (final row in rows.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: context.isMobile ? 78 : 140,
                    child: Text(
                      row.key,
                      style: AppText.body(14, color: AppColors.nightMuted),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      row.value,
                      style: AppText.body(14, color: AppColors.white),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class ReviewStep extends StatelessWidget {
  const ReviewStep(this.controller, {super.key});

  final BookingController controller;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Summary(controller),
      if (controller.error != null) ...[
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: Text(
            controller.error!,
            style: AppText.body(14, color: const Color(0xFFFF8A80)),
          ),
        ),
      ],
      const SizedBox(height: 20),
      PillButton(
        Env.hasBackend ? 'Confirm booking' : 'Prepare request',
        onTap: controller.confirm,
        busy: controller.busy,
        light: true,
        expand: true,
      ),
      const SizedBox(height: 8),
      TextButton(
        onPressed: controller.busy
            ? null
            : () => controller.back(BookingStep.schedule),
        child: const Text('Back'),
      ),
    ],
  );
}

class DoneStep extends StatelessWidget {
  const DoneStep(this.controller, {super.key, required this.hostName});

  final BookingController controller;
  final String hostName;

  @override
  Widget build(BuildContext context) {
    final confirmed = controller.status == BookingStatus.confirmed;
    final message = BookingMessage.text(controller.brief, controller.slot!);
    const hasEmail = SiteConfig.email != '';
    const hasWhatsApp = SiteConfig.whatsappNumber != '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 600),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: Icon(
            confirmed ? Icons.check_circle_rounded : Icons.send_rounded,
            size: 56,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          confirmed
              ? 'Your time is reserved. I\'ll email you the meeting link.'
              : hasEmail || hasWhatsApp
              ? 'Your time is not reserved yet. Send this request so I '
                    'can confirm it with you.'
              : 'Online booking isn\'t connected yet, so nothing was sent '
                    'or reserved. You can copy your request below.',
          textAlign: TextAlign.center,
          style: AppText.body(16, color: AppColors.nightMuted),
        ),
        const SizedBox(height: 20),
        _Summary(controller),
        const SizedBox(height: 20),
        if (confirmed)
          PillButton(
            'Add to Google Calendar',
            light: true,
            expand: true,
            onTap: () => WebBridge.open(
              BookingMessage.googleCalendar(hostName, controller.slot!),
            ),
          )
        else ...[
          if (hasWhatsApp)
            PillButton(
              'Send on WhatsApp',
              light: true,
              expand: true,
              onTap: () => WebBridge.open(
                BookingMessage.whatsapp(SiteConfig.whatsappNumber, message),
              ),
            ),
          if (hasEmail) ...[
            const SizedBox(height: 12),
            PillButton(
              'Send by email',
              light: true,
              expand: true,
              onTap: () => WebBridge.open(
                BookingMessage.mailto(SiteConfig.email, message),
              ),
            ),
          ],
          const SizedBox(height: 8),
          _CopyButton(message),
        ],
      ],
    );
  }
}

class _CopyButton extends StatefulWidget {
  const _CopyButton(this.message);

  final String message;

  @override
  State<_CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<_CopyButton> {
  bool _copied = false;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    icon: Icon(_copied ? Icons.check_rounded : Icons.copy_rounded, size: 18),
    label: Text(_copied ? 'Copied' : 'Copy request'),
    onPressed: () async {
      await Clipboard.setData(ClipboardData(text: widget.message));
      if (mounted) setState(() => _copied = true);
    },
  );
}
