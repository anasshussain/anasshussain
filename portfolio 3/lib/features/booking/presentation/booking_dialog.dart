import 'package:flutter/material.dart';

import '../../../core/config/site_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ui.dart';
import '../domain/booking.dart';
import 'booking_controller.dart';
import 'details_step.dart';
import 'result_steps.dart';
import 'schedule_step.dart';

Future<void> showBookingDialog(
  BuildContext context,
  BookingRepository repository,
) => showGeneralDialog<void>(
  context: context,
  barrierDismissible: false,
  barrierColor: const Color(0x99000000),
  transitionDuration: const Duration(milliseconds: 320),
  pageBuilder: (_, __, ___) => _BookingDialog(repository),
  transitionBuilder: (_, animation, __, child) {
    final curve = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: curve,
      child: ScaleTransition(
        scale: Tween(begin: 0.96, end: 1.0).animate(curve),
        child: child,
      ),
    );
  },
);

class _BookingDialog extends StatefulWidget {
  const _BookingDialog(this.repository);

  final BookingRepository repository;

  @override
  State<_BookingDialog> createState() => _BookingDialogState();
}

class _BookingDialogState extends State<_BookingDialog> {
  late final _controller = BookingController(widget.repository);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobile;
    return Theme(
      data: buildDialogTheme(),
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final step = _controller.step;
          final (eyebrow, title) = switch (step) {
            BookingStep.details => (
              'Start a project',
              'Tell me what you\'re building.',
            ),
            BookingStep.schedule => (
              'Book a discovery call',
              'Choose a time that works for you.',
            ),
            BookingStep.review => (
              'Book a discovery call',
              'Check your details.',
            ),
            BookingStep.done =>
              _controller.status == BookingStatus.confirmed
                  ? ('All set', 'Your call is booked.')
                  : ('One last step', 'Send your request.'),
          };
          return SafeArea(
            child: Dialog(
              backgroundColor: AppColors.sheet,
              insetPadding: EdgeInsets.all(mobile ? 10 : 24),
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(mobile ? 24 : 40),
                side: const BorderSide(color: AppColors.nightLine),
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                width: step == BookingStep.schedule ? 1000 : 780,
                child: SingleChildScrollView(
                  key: ValueKey(step), // each step starts at the top
                  padding: EdgeInsets.all(mobile ? 22 : 44),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  eyebrow.toUpperCase(),
                                  style: AppText.eyebrow(
                                    color: AppColors.nightMuted,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Semantics(
                                  header: true,
                                  child: Text(
                                    title,
                                    style: AppText.display(
                                      mobile ? 28 : 40,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          IconButton.outlined(
                            tooltip: 'Close',
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      switch (step) {
                        BookingStep.details => DetailsStep(_controller),
                        BookingStep.schedule => ScheduleStep(_controller),
                        BookingStep.review => ReviewStep(_controller),
                        BookingStep.done => DoneStep(
                          _controller,
                          hostName: SiteConfig.name,
                        ),
                      },
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}