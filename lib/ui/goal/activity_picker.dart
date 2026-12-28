import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/activities.dart';
import '../../l10n/app_localizations.dart';
import '../kit.dart';
import '../theme.dart';

/// Icons to choose an activity from, as many to a row as fit.
class ActivityGrid extends StatelessWidget {
  const ActivityGrid({
    super.key,
    required this.kinds,
    required this.selected,
    required this.onChanged,
  });

  final List<ActivityKind> kinds;
  final ActivityKind? selected;
  final ValueChanged<ActivityKind> onChanged;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final least = 74 * min(1.6, MediaQuery.textScalerOf(context).scale(1));
    return LayoutBuilder(
      builder: (context, box) {
        final columns = max(2, (box.maxWidth + _gap) ~/ (least + _gap));
        return Column(
          children: [
            for (var i = 0; i < kinds.length; i += columns) ...[
              if (i > 0) const SizedBox(height: _gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = i; j < i + columns; j++) ...[
                      if (j > i) const SizedBox(width: _gap),
                      Expanded(
                        child: j < kinds.length
                            ? _Tile(
                                kinds[j],
                                selected: kinds[j] == selected,
                                onTap: () => onChanged(kinds[j]),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.kind, {required this.selected, required this.onTap});

  final ActivityKind kind;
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
      child: Container(
        constraints: const BoxConstraints(minHeight: 78),
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 9),
        decoration: BoxDecoration(
          color: c.fill,
          gradient: selected ? NightSky.line : null,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(kind.icon, size: 23, color: selected ? Colors.white : c.ink),
            const SizedBox(height: 7),
            Expanded(
              child: Center(
                child: Text(
                  kind.title.of(context.lang),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: geist(
                    12.5,
                    500,
                    color: selected ? Colors.white : c.ink,
                    height: 1.15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _durations = [15, 30, 45, 60, 90, 120];

/// How long and how hard. Folds away for what lasts the whole day.
class EffortFields extends StatelessWidget {
  const EffortFields({
    super.key,
    required this.kind,
    required this.minutes,
    required this.effort,
    required this.onChanged,
  });

  final ActivityKind kind;
  final int minutes;
  final Effort effort;
  final void Function(int minutes, Effort effort) onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnimatedSize(
      duration: context.reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: kind.isWholeDay
          ? const SizedBox(width: double.infinity)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FieldTitle(
                  l10n.durationLabel,
                  value: l10n.durationMinutes(minutes),
                ),
                Segments<int>(
                  values: _durations,
                  selected: minutes,
                  label: (m) => '$m',
                  onChanged: (m) => onChanged(m, effort),
                ),
                FieldTitle(l10n.activityEffort),
                Segments<Effort>(
                  values: Effort.values,
                  selected: effort,
                  label: (e) => switch (e) {
                    Effort.easy => l10n.effortEasy,
                    Effort.medium => l10n.effortMedium,
                    Effort.hard => l10n.effortHard,
                  },
                  onChanged: (e) => onChanged(minutes, e),
                ),
              ],
            ),
    );
  }
}

/// Names the field below it, with its value on the right.
class FieldTitle extends StatelessWidget {
  const FieldTitle(this.title, {super.key, this.value});

  final String title;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 20, 2, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: geist(15, 600, color: c.ink)),
          ),
          if (value != null)
            Text(value!, style: geist(15, 500, color: c.muted, tabular: true)),
        ],
      ),
    );
  }
}
