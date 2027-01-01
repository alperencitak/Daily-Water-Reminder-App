import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remindertodrinkwaterapp/modules/module.dart';
import 'package:remindertodrinkwaterapp/ui/features/features_screen.dart';
import 'package:remindertodrinkwaterapp/ui/features/figures.dart';
import 'package:remindertodrinkwaterapp/ui/features/guide_page.dart';
import 'package:remindertodrinkwaterapp/ui/features/module_tile.dart';
import 'package:remindertodrinkwaterapp/ui/kit.dart';
import 'package:remindertodrinkwaterapp/ui/theme.dart';

import 'common.dart';
import 'shot.dart';

void main() {
  setUpAll(loadPreviewFonts);
  Widget page() => const Scaffold(body: FeaturesScreen());
  const all = Module.values;
  shot('features', page, modules: const [Module.steps, Module.move]);
  shot(
    'features_dark_en',
    page,
    modules: all,
    plus: true,
    dark: true,
    lang: 'en',
  );
  shot('features_free_dark', page, dark: true);
  shot('features_free_big', page, textScale: 1.6);
  Widget fasting() => modulePage(Module.fasting);
  for (final dark in [false, true]) {
    final suffix = dark ? '_dark' : '';
    shot('fast_first$suffix', fasting, dark: dark, days: 0);
    shot('fast_low$suffix', fasting, dark: dark, modules: all, scroll: 700);
  }
  shot('fast_big_en', fasting, lang: 'en', textScale: 1.6, scroll: 700);
  for (final m in all) {
    shot('module_${m.name}', () => modulePage(m), modules: all, plus: true);
  }
  for (final m in all.where((m) => m.plus)) {
    shot('free_${m.name}', () => modulePage(m), modules: all);
  }
  shot('figures', () => const _Figures());
  shot('figures_dark', () => const _Figures(), dark: true);
  shot(
    'guide_move',
    () => GuidePage(module: Module.move, steps: stretchSteps),
    modules: all,
    plus: true,
  );
}

/// Every exercise at a few moments of its movement.
class _Figures extends StatelessWidget {
  const _Figures();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.page,
    child: GridView.count(
      crossAxisCount: 4,
      children: [
        for (final step in stretchSteps)
          for (final t in const [0.0, 0.8, 1.6, 3.4])
            CustomPaint(
              painter: _Pose(step, t, onTint(context, Module.move.color)),
            ),
      ],
    ),
  );
}

class _Pose extends CustomPainter {
  const _Pose(this.step, this.t, this.color);

  final GuideStep step;
  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      step.paint(canvas, size.width, t, color);

  @override
  bool shouldRepaint(_Pose old) => true;
}
