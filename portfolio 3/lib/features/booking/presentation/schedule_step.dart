import 'package:flutter/material.dart';
import '../../../core/config/site_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ui.dart';
import 'booking_controller.dart';
import 'formatting.dart';

class ScheduleStep extends StatefulWidget {
  const ScheduleStep(this.controller, {super.key});

  final BookingController controller;

  @override
  State<ScheduleStep> createState() => _ScheduleStepState();
}

class _ScheduleStepState extends State<ScheduleStep> {
  DateTime? _month;

  BookingController get c => widget.controller;

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (c.busy) {
      content = const Padding(
        padding: EdgeInsets.all(80),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (c.days.isEmpty) {
      content = Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            Text(
              c.loadFailed
                  ? 'Could not load available times.'
                  : 'No open times in the coming weeks.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            PillButton('Try again', onTap: c.loadSlots, light: true),
          ],
        ),
      );
    } else {
      content = LayoutBuilder(
        builder: (context, box) {
          if (box.maxWidth >= 820) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 220, child: _info()),
                const SizedBox(width: 24),
                Expanded(child: _calendar()),
                const SizedBox(width: 24),
                SizedBox(width: 180, child: _times()),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _info(),
              const SizedBox(height: 24),
              _calendar(),
              const SizedBox(height: 24),
              _times(),
            ],
          );
        },
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => c.back(BookingStep.details),
            child: const Text('Edit details'),
          ),
        ),
        if (c.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                c.error!,
                style: AppText.body(14, color: const Color(0xFFFF8A80)),
              ),
            ),
          ),
        Container(
          padding: EdgeInsets.all(context.isMobile ? 12 : 24),
          decoration: BoxDecoration(
            color: AppColors.night,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.nightLine),
          ),
          child: content,
        ),
      ],
    );
  }

  Widget _info() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const CircleAvatar(
        radius: 20,
        backgroundImage: AssetImage('assets/images/avatar.webp'),
      ),
      const SizedBox(height: 12),
      Text(
        SiteConfig.name,
        style: AppText.body(14, color: AppColors.nightMuted),
      ),
      Text(
        'Project Discovery Call',
        style: AppText.display(
          22,
          color: AppColors.white,
        ).copyWith(height: 1.25),
      ),
      const SizedBox(height: 10),
      Text(
        'A quick 30-min call to discuss your app, timeline, and see if '
        'we\'re a good fit.',
        style: AppText.body(14, color: AppColors.nightMuted),
      ),
      const SizedBox(height: 16),
      const _Fact(Icons.schedule_rounded, '30 min'),
      const _Fact(Icons.videocam_outlined, 'Online video call'),
      _Fact(
        Icons.language_rounded,
        'Your time (${DateTime.now().timeZoneName})',
      ),
    ],
  );

  Widget _calendar() {
    final first = c.days.keys.first;
    final last = c.days.keys.last;
    final chosen = c.day ?? first;
    final month = _month ?? DateTime(chosen.year, chosen.month);
    final canPrev = month.isAfter(DateTime(first.year, first.month));
    final canNext = month.isBefore(DateTime(last.year, last.month));
    final blanks = month.weekday % 7; // week starts on Sunday
    final count = DateTime(month.year, month.month + 1, 0).day;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${monthNames[month.month - 1]} ${month.year}',
                style: AppText.body(
                  17,
                  color: AppColors.white,
                  weight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Previous month',
              onPressed: canPrev
                  ? () => setState(
                      () => _month = DateTime(month.year, month.month - 1),
                    )
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            IconButton(
              tooltip: 'Next month',
              onPressed: canNext
                  ? () => setState(
                      () => _month = DateTime(month.year, month.month + 1),
                    )
                  : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          children: [
            for (final d in const ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
              Center(
                child: Text(
                  d,
                  style: AppText.eyebrow(color: AppColors.nightMuted),
                ),
              ),
            for (var i = 0; i < blanks; i++) const SizedBox.shrink(),
            for (var d = 1; d <= count; d++)
              _day(DateTime(month.year, month.month, d)),
          ],
        ),
      ],
    );
  }

  Widget _day(DateTime date) {
    final open = c.days.containsKey(date);
    final selected = c.day == date;
    return Pressable(
      label: longDate(date),
      selected: selected,
      onTap: open ? () => c.selectDay(date) : null,
      builder: (_, active) => AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: selected
              ? AppColors.white
              : open
              ? Color(active ? 0xFF55555A : 0xFF38383B)
              : Colors.transparent,
        ),
        child: ExcludeSemantics(
          child: Text(
            '${date.day}',
            style: AppText.body(
              14,
              weight: FontWeight.w500,
              color: selected
                  ? AppColors.ink
                  : open
                  ? AppColors.white
                  : const Color(0xFF66666C),
            ),
          ),
        ),
      ),
    );
  }

  bool _use24h = false;

  Widget _times() {
    final day = c.day;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (day != null)
          Text(
            longDate(day),
            style: AppText.body(
              14,
              color: AppColors.white,
              weight: FontWeight.w600,
            ),
          ),
        const SizedBox(height: 10),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('12h')),
            ButtonSegment(value: true, label: Text('24h')),
          ],
          selected: {_use24h},
          onSelectionChanged: (v) => setState(() => _use24h = v.first),
        ),
        const SizedBox(height: 10),
        for (final slot in c.days[day] ?? const <DateTime>[])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
                side: const BorderSide(color: Color(0x40FFFFFF)),
              ),
              onPressed: () => c.selectSlot(slot),
              child: Text(clock(slot.toLocal(), use24h: _use24h)),
            ),
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Icon(icon, size: 18, color: AppColors.nightMuted),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: AppText.body(14, color: AppColors.white)),
        ),
      ],
    ),
  );
}