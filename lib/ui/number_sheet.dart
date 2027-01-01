import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'kit.dart';
import 'ruler.dart';
import 'theme.dart';

/// Asks for one number with a ruler. Returns null when dismissed.
Future<double?> showNumberSheet(
  BuildContext context, {
  required String title,
  required double value,
  required double min,
  required double max,
  required double step,
  required String Function(double) format,
  String Function(double)? tick,
  String unit = '',
  String? body,
  int major = 5,
}) => openSheet<double>(
  context,
  (_) => _NumberSheet(
    title: title,
    body: body,
    value: value.clamp(min, max),
    min: min,
    max: max,
    step: step,
    major: major,
    unit: unit,
    format: format,
    tick: tick ?? format,
  ),
);

class _NumberSheet extends StatefulWidget {
  const _NumberSheet({
    required this.title,
    required this.body,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.major,
    required this.unit,
    required this.format,
    required this.tick,
  });

  final String title;
  final String? body;
  final double value;
  final double min;
  final double max;
  final double step;
  final int major;
  final String unit;
  final String Function(double) format;
  final String Function(double) tick;

  @override
  State<_NumberSheet> createState() => _NumberSheetState();
}

class _NumberSheetState extends State<_NumberSheet> {
  late double _value = widget.value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        SheetHeader(widget.title, body: widget.body),
        const SizedBox(height: 20),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text.rich(
            TextSpan(
              text: widget.format(_value),
              style: geist(64, 600, color: c.ink, height: 1, tabular: true),
              children: [
                if (widget.unit.isNotEmpty)
                  TextSpan(
                    text: ' ${widget.unit}',
                    style: geist(24, 500, color: c.muted),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Ruler(
          value: _value,
          min: widget.min,
          max: widget.max,
          step: widget.step,
          major: widget.major,
          label: widget.tick,
          semanticValue: (v) => '${widget.format(v)} ${widget.unit}',
          onChanged: (v) => setState(() => _value = v),
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: AppLocalizations.of(context).save,
          onTap: () => Navigator.pop(context, _value),
        ),
      ],
    );
  }
}
