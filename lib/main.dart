import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'ai/ai_client.dart';
import 'data/models.dart';
import 'data/water_repository.dart';
import 'data/weather_api.dart';
import 'l10n/app_localizations.dart';
import 'modules/module.dart';
import 'modules/module_state.dart';
import 'services/background.dart';
import 'services/home_widget_service.dart';
import 'services/native_bridge.dart';
import 'services/notification_service.dart';
import 'state/analysis_state.dart';
import 'state/app_state.dart';
import 'state/premium_state.dart';
import 'state/weather_state.dart';
import 'ui/bob/bob_clips.dart';
import 'ui/shaders.dart';
import 'ui/shell.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));

  final repo = WaterRepository();
  await migrateFromNativeApp(repo);
  final notifications = NotificationService.instance;
  await notifications.init();
  await notifications.readLaunch();
  await Future.wait([Shaders.load(), BobStill.load()]);

  final water = AppState(repo, notifications);
  await water.load();
  final modules = ModuleState(repo, notifications);
  await modules.load();
  final ai = AiClient(repo);
  final analysis = AnalysisState(repo, water, modules, ai);
  await analysis.load();
  final premium = PremiumState(repo, ai);
  final weather = WeatherState(repo, water, premium, WeatherApi());
  followSteps(water, modules);
  followPlus(water, premium);

  final greeting = await Greeting.pick(repo, water);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: water),
        ChangeNotifierProvider.value(value: modules),
        ChangeNotifierProvider.value(value: analysis),
        ChangeNotifierProvider.value(value: premium),
        ChangeNotifierProvider.value(value: weather),
      ],
      child: WaterApp(
        home: AppRoot(repo: repo, greeting: greeting),
      ),
    ),
  );

  unawaited(premium.init().then((_) => weather.load()));
  unawaited(registerHomeWidget());
  unawaited(registerBackgroundRescheduling());
}

/// Lets the step counter raise the goal of the day.
void followSteps(AppState water, ModuleState modules) {
  void sync() {
    if (!modules.data.has(Module.steps)) {
      unawaited(water.stepsChanged(null));
    } else if (modules.stepsOn(appNow()) case final day?) {
      unawaited(water.stepsChanged(day.steps));
    }
  }

  modules.addListener(sync);
  sync();
}

/// The goal only adapts by itself for members. Waits for the first answer, so
/// nobody loses today's extras while the app is starting.
void followPlus(AppState water, PremiumState premium) =>
    premium.addListener(() => unawaited(water.setAdaptive(premium.isPlus)));

class WaterApp extends StatelessWidget {
  const WaterApp({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    themeMode: context.select<AppState, ThemeMode>((s) => s.settings.themeMode),
    // Null follows the phone.
    locale: switch (context.select<AppState, String?>(
      (s) => s.settings.language,
    )) {
      null => null,
      final code => Locale(code),
    },
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    // Pages pushed on top get readable system bars too.
    builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: pageOverlay(context),
      child: child!,
    ),
    home: home,
  );
}
