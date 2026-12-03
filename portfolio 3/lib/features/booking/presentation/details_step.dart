import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ui.dart';
import '../domain/booking.dart';
import 'booking_controller.dart';

class DetailsStep extends StatefulWidget {
  const DetailsStep(this.controller, {super.key});

  final BookingController controller;

  @override
  State<DetailsStep> createState() => _DetailsStepState();
}

class _DetailsStepState extends State<DetailsStep> {
  final _form = GlobalKey<FormState>();
  late final ProjectBrief _initial = widget.controller.brief;
  late final _name = TextEditingController(text: _initial.name);
  late final _email = TextEditingController(text: _initial.email);
  late final _idea = TextEditingController(text: _initial.idea);
  late String? _timeline = _initial.timeline;
  late String? _budget = _initial.budget;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _idea.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    widget.controller.submitDetails(
      ProjectBrief(
        name: _name.text,
        email: _email.text,
        idea: _idea.text,
        timeline: _timeline,
        budget: _budget,
      ),
    );
  }

  Widget _labeled(String label, Widget field) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppText.body(15, color: const Color(0xFFD4D4D8))),
      const SizedBox(height: 8),
      Semantics(label: label, child: field),
    ],
  );

  Widget _dropdown(
    String label,
    List<String> options,
    String? value,
    ValueChanged<String?> onChanged,
  ) => _labeled(
    label,
    DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      hint: const Text('Select one'),
      dropdownColor: AppColors.field,
      borderRadius: BorderRadius.circular(16),
      validator: Validators.choice,
      onChanged: onChanged,
      items: [
        for (final o in options) DropdownMenuItem(value: o, child: Text(o)),
      ],
    ),
  );

  /// Two columns on wide screens, stacked on phones.
  Widget _pair(Widget a, Widget b) => context.isMobile
      ? Column(children: [a, const SizedBox(height: 18), b])
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: a),
            const SizedBox(width: 24),
            Expanded(child: b),
          ],
        );

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'A few details help me understand the product, scope, and '
          'whether we\'re a good fit.',
          style: AppText.body(16, color: AppColors.nightMuted),
        ),
        const SizedBox(height: 28),
        _pair(
          _labeled(
            'Name',
            TextFormField(
              controller: _name,
              validator: Validators.name,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              inputFormatters: [LengthLimitingTextInputFormatter(80)],
            ),
          ),
          _labeled(
            'Email',
            TextFormField(
              controller: _email,
              validator: Validators.email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              inputFormatters: [LengthLimitingTextInputFormatter(254)],
            ),
          ),
        ),
        const SizedBox(height: 18),
        _labeled(
          'What are you looking to build?',
          TextFormField(
            controller: _idea,
            validator: Validators.idea,
            minLines: 4,
            maxLines: 6,
            inputFormatters: [LengthLimitingTextInputFormatter(1500)],
          ),
        ),
        const SizedBox(height: 18),
        _pair(
          _dropdown(
            'Expected timeline',
            ProjectBrief.timelines,
            _timeline,
            (v) => _timeline = v,
          ),
          _dropdown(
            'Approximate budget',
            ProjectBrief.budgets,
            _budget,
            (v) => _budget = v,
          ),
        ),
        const SizedBox(height: 28),
        PillButton('Continue', onTap: _submit, light: true, expand: true),
      ],
    ),
  );
}