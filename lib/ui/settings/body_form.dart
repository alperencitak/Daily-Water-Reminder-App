import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/goal.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../icons.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../ruler.dart';
import '../theme.dart';

/// Weight and activity, used by the goal page and the first-run setup.
class BodyForm extends StatelessWidget {
  const BodyForm({
    super.key,
    required this.kg,
    required this.activity,
    required this.onChanged,
  });

  final int kg;
  final Activity activity;
  final void Function(int kg, Activity activity) onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final pounds = volumeOf(context).unit == VolumeUnit.oz;
    int shown(double kg) => pounds ? (kg * lbPerKg).round() : kg.round();
    final unit = pounds ? 'lb' : 'kg';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(l10n.weight, style: geist(16, 500, color: c.muted)),
            ),
            Text.rich(
              TextSpan(
                text: '${shown(kg.toDouble())}',
                style: geist(36, 600, color: c.ink, height: 1, tabular: true),
                children: [
                  TextSpan(
                    text: ' $unit',
                    style: geist(18, 500, color: c.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Ruler(
          value: kg.toDouble(),
          min: 30,
          max: 180,
          step: 1,
          label: (v) => '${shown(v)}',
          semanticValue: (v) => '${shown(v)} $unit',
          onChanged: (v) => onChanged(v.round(), activity),
        ),
        const SizedBox(height: 14),
        Text(l10n.activityLevel, style: geist(16, 500, color: c.muted)),
        const SizedBox(height: 10),
        for (final row in const [
          [Activity.calm, Activity.moving],
          [Activity.light, Activity.hard],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, a) in row.indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceTile(
                        icon: switch (a) {
                          Activity.calm => AppIcons.armchair,
                          Activity.moving => AppIcons.footprints,
                          Activity.light => AppIcons.heartPulse,
                          Activity.hard => AppIcons.dumbbell,
                        },
                        label: switch (a) {
                          Activity.calm => l10n.activity1,
                          Activity.moving => l10n.activity2,
                          Activity.light => l10n.activity3,
                          Activity.hard => l10n.activity4,
                        },
                        selected: a == activity,
                        onTap: () => onChanged(kg, a),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// One of a few options, with an icon.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      selected: selected,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: c.fill,
          gradient: selected ? NightSky.line : null,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? Colors.white : c.muted, size: 21),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                label,
                style: geist(
                  15,
                  500,
                  color: selected ? Colors.white : c.ink,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
