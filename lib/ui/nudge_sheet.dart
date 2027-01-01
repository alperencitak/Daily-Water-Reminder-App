import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../content/format.dart';
import '../l10n/app_localizations.dart';
import '../services/home_widget_service.dart';
import '../services/nudges.dart';
import '../state/app_state.dart';
import 'icons.dart';
import 'kit.dart';
import 'log_drink.dart';
import 'plus/paywall_screen.dart';
import 'plus/plus_pass.dart';
import 'tank/tank_painter.dart';
import 'theme.dart';
import 'widgets/aurora.dart';
import 'widgets/glass_icon.dart';

/// Suggests the home screen widget or Plus. See [Nudges] for when.
Future<void> showNudge(BuildContext context, Nudge nudge) async {
  final yes = await openSheet<bool>(
    context,
    (_) => switch (nudge) {
      Nudge.widget => const _WidgetNudge(),
      Nudge.plus => const _PlusNudge(),
    },
    // Special in the light theme as well.
    color: nudge == Nudge.plus ? Sea.deep : null,
  );
  if (yes != true) return;
  switch (nudge) {
    case Nudge.widget:
      await pinHomeWidget();
    case Nudge.plus:
      if (context.mounted) await openPaywall(context, PlusTopic.adaptiveGoal);
  }
}

class _Answers extends StatelessWidget {
  const _Answers(this.label, {this.soft});

  final String label;

  /// Of the second answer, on a dark sheet.
  final Color? soft;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      PrimaryButton(label: label, onTap: () => Navigator.pop(context, true)),
      const SizedBox(height: 4),
      TextButton(
        style: TextButton.styleFrom(foregroundColor: soft),
        onPressed: () => Navigator.pop(context, false),
        child: Text(AppLocalizations.of(context).notNow),
      ),
    ],
  );
}

class _WidgetNudge extends StatelessWidget {
  const _WidgetNudge();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        const ExcludeSemantics(child: _HomeScreen()),
        const SizedBox(height: 20),
        SheetHeader(l10n.nudgeWidgetTitle, body: l10n.nudgeWidgetBody),
        const SizedBox(height: 22),
        _Answers(l10n.nudgeWidgetButton),
      ],
    );
  }
}

/// Made out to the user: their card, their streak, and what they get.
class _PlusNudge extends StatelessWidget {
  const _PlusNudge();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.read<AppState>();
    final name = state.settings.name.trim();
    final streak = state.stats.currentStreak;
    Widget perks(List<(IconData, String)> pair) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (icon, text)) in pair.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: _Perk(icon, text)),
          ],
        ],
      ),
    );
    return Column(
      children: [
        const SizedBox(height: 14),
        const ExcludeSemantics(child: PlusPass()),
        const SizedBox(height: 40),
        Semantics(
          header: true,
          child: Text(
            name.isEmpty
                ? l10n.nudgePlusTitleNoName
                : l10n.nudgePlusTitle(name),
            textAlign: TextAlign.center,
            style: geist(28, 650, color: onAurora, height: 1.12),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          // Two days are not much of a streak yet.
          streak > 2 ? l10n.nudgePlusStreak(streak) : l10n.nudgePlusBody,
          textAlign: TextAlign.center,
          style: geist(16, 400, color: onAuroraSoft, height: 1.4),
        ),
        const SizedBox(height: 22),
        perks([
          (AppIcons.calendarRange, l10n.perkWeek),
          (AppIcons.thermometerSun, l10n.perkWeather),
        ]),
        const SizedBox(height: 10),
        perks([
          (AppIcons.layoutGrid, l10n.perkAll),
          (AppIcons.ban, l10n.plusNoAds),
        ]),
        const SizedBox(height: 22),
        _Answers(l10n.nudgePlusButton, soft: onAuroraSoft),
      ],
    );
  }
}

class _Perk extends StatelessWidget {
  const _Perk(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 13, 12, 13),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
    ),
    child: Row(
      children: [
        Icon(icon, size: 21, color: const Color(0xFF8AD5FF)),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            text,
            style: geist(14.5, 550, color: Colors.white, height: 1.25),
          ),
        ),
      ],
    ),
  );
}

/// The widget between a few apps, with today's numbers.
class _HomeScreen extends StatelessWidget {
  const _HomeScreen();

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    Widget app() => Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: dark ? 0.12 : 0.55),
        borderRadius: BorderRadius.circular(14),
      ),
    );
    Widget apps() => Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [app(), app(), app()],
    );
    return Container(
      height: 208,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF16405F), Color(0xFF0A2238)]
              : const [Color(0xFFCDEBFC), Color(0xFF9BD6F8)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 330,
          height: 208,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [apps(), const _WidgetPicture(), apps()],
          ),
        ),
      ),
    );
  }
}

/// What WaterWidgetProvider.kt draws.
class _WidgetPicture extends StatelessWidget {
  const _WidgetPicture();

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final volume = volumeOf(context);
    final today = state.today;
    const look = TankLook.day;
    final share = today.progress.clamp(0.0, 1.0);
    Text text(String s, double size, int weight, Color color) => Text(
      s,
      maxLines: 1,
      textScaler: TextScaler.noScaling,
      style: geist(size, weight, color: color),
    );
    return Container(
      width: 158,
      height: 158,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: look.air.ground,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40063A63),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _WaterPainter(look, 0.06 + 0.88 * share),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              text(
                percentText(
                  share,
                  Localizations.localeOf(context).languageCode,
                ),
                13,
                600,
                look.soft,
              ),
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: text(volume.number(today.totalMl), 34, 600, look.ink),
              ),
              text('/ ${volume(today.goalMl)}', 13, 500, look.soft),
              const Spacer(),
              Container(
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0x99FFFFFF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: text(
                  '+${volume(state.settings.cupMl)}',
                  14,
                  600,
                  look.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WaterPainter extends CustomPainter {
  _WaterPainter(this.look, this.level);

  final TankLook look;
  final double level;

  @override
  void paint(Canvas canvas, Size size) {
    final top = size.height * (1 - level);
    final surface = wave(size.width, top, 3);
    canvas
      ..drawPath(
        Path.from(surface)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close(),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [look.shallow, look.mid, look.deep],
          ).createShader(Rect.fromLTRB(0, top, size.width, size.height)),
      )
      ..drawPath(
        surface,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = look.skin,
      );
  }

  @override
  bool shouldRepaint(_WaterPainter old) =>
      old.level != level || old.look != look;
}
