// ignore_for_file: depend_on_referenced_packages
// A made-up user with five weeks of history, for screenshots.
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:remindertodrinkwaterapp/ai/ai_client.dart';
import 'package:remindertodrinkwaterapp/ai/analysis.dart';
import 'package:remindertodrinkwaterapp/ai/period.dart';
import 'package:remindertodrinkwaterapp/data/activities.dart';
import 'package:remindertodrinkwaterapp/data/models.dart';
import 'package:remindertodrinkwaterapp/data/stats.dart';
import 'package:remindertodrinkwaterapp/data/water_repository.dart';
import 'package:remindertodrinkwaterapp/data/weather_api.dart';
import 'package:remindertodrinkwaterapp/l10n/app_localizations.dart';
import 'package:remindertodrinkwaterapp/modules/module.dart';
import 'package:remindertodrinkwaterapp/modules/module_data.dart';
import 'package:remindertodrinkwaterapp/modules/module_state.dart';
import 'package:remindertodrinkwaterapp/modules/steps.dart';
import 'package:remindertodrinkwaterapp/services/notification_service.dart';
import 'package:remindertodrinkwaterapp/state/analysis_state.dart';
import 'package:remindertodrinkwaterapp/state/app_state.dart';
import 'package:remindertodrinkwaterapp/state/premium_state.dart';
import 'package:remindertodrinkwaterapp/state/weather_state.dart';
import 'package:remindertodrinkwaterapp/ui/theme.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Gym three times a week, a long walk on Sundays.
const sampleWeek = [
  WeeklyActivity(
    id: 1,
    kind: ActivityKind.gym,
    days: {1, 4, 6},
    at: 18 * 60 + 30,
  ),
  WeeklyActivity(
    id: 2,
    kind: ActivityKind.walk,
    days: {7},
    minutes: 90,
    effort: Effort.easy,
  ),
];

const sampleOffers = [
  PlusOffer(
    yearly: true,
    price: '₺399,99',
    rawPrice: 399.99,
    currency: 'TRY',
    trialDays: 7,
  ),
  PlusOffer(
    yearly: false,
    price: '₺59,99',
    rawPrice: 59.99,
    currency: 'TRY',
    trialDays: 0,
  ),
];

/// Today's drinks for a rough share of the goal.
List<DrinkEntry> _today(DateTime now, double share) {
  final day = dateOnly(now);
  DrinkEntry at(int h, int m, int ml) =>
      DrinkEntry(DateTime(day.year, day.month, day.day, h, m), ml);
  final all = [
    at(7, 40, 250),
    at(8, 55, 200),
    at(10, 20, 250),
    at(11, 50, 330),
    at(13, 5, 250),
    at(13, 55, 200),
    at(15, 10, 330),
    at(16, 30, 250),
    at(18, 10, 250),
    at(20, 0, 250),
  ];
  final result = <DrinkEntry>[];
  var sum = 0;
  for (final e in all) {
    if (sum >= 2400 * share || e.time.isAfter(now)) break;
    result.add(e);
    sum += e.ml;
  }
  return result;
}

class Sample {
  Sample._(this.app, this.modules, this.analysis, this.premium, this.weather);

  final AppState app;
  final ModuleState modules;
  final AnalysisState analysis;
  final PremiumState premium;
  final WeatherState weather;

  static Future<Sample> create({
    required DateTime now,
    double share = 0.62,
    bool plus = false,
    int days = 34,
    String name = 'Deniz',
    String aiUrl = 'https://ai.example',
    http.Client? aiHttp,
    bool tilt = false,
    List<Module> enabled = const [],
    List<WeeklyActivity> week = const [],
    String lang = 'tr',
  }) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    appNow = () => now;
    final repo = WaterRepository();
    final app = AppState(repo, NotificationService.instance);
    app.settings = AppSettings(
      goalMl: 2400,
      cupMl: 250,
      wakeMinutes: 7 * 60 + 30,
      sleepMinutes: 23 * 60,
      name: name,
      tilt: tilt,
      week: week,
      adaptive: plus,
    );
    final today = dateOnly(now);
    app.today = DayLog(
      date: today,
      goalMl: 2400,
      entries: _today(now, share),
    ).synced(app.settings);
    const past = [
      2500, 2450, 2600, 2420, 1700, 2480, 2200, 2550, 2480, 2430, //
      2500, 2610, 1450, 1900, 2300, 2400, 2520, 2470, 1600, 2410,
      2480, 2500, 1390, 2440, 2560, 2480, 2000, 2430, 2500, 2470,
      1850, 2420, 2410, 2450,
    ];
    final random = Random(4);
    app.history = [
      for (var i = min(days, past.length); i >= 1; i--)
        _day(
          DateTime(today.year, today.month, today.day - i),
          past[past.length - i],
          random,
        ),
      app.today,
    ];
    app.stats = WaterStats.from(app.history, now);
    app.loaded = true;
    final modules = ModuleState(repo, NotificationService.instance);
    modules
      ..data = days == 0
          ? ModuleData(enabled: enabled)
          : _moduleData(now, enabled, lang)
      ..steps = _steps(now);
    final ai = AiClient(repo, client: aiHttp, baseUrl: aiUrl);
    final analysis = AnalysisState(repo, app, modules, ai)..consented = true;
    // ignore: invalid_use_of_visible_for_testing_member
    final premium = PremiumState(repo, ai)..debugSet(plus: plus);
    final weather = WeatherState(repo, app, premium, WeatherApi());
    return Sample._(app, modules, analysis, premium, weather);
  }

  static List<StepDay> _steps(DateTime now) {
    final random = Random(9);
    final today = dateOnly(now);
    return [
      for (var i = 9; i >= 0; i--)
        () {
          final hours = [
            for (var h = 0; h < 24; h++)
              i == 0 && h > now.hour
                  ? 0
                  : switch (h) {
                      < 7 || > 22 => 0,
                      8 || 18 => 1300 + random.nextInt(700),
                      12 => 800 + random.nextInt(500),
                      _ => random.nextInt(420),
                    },
          ];
          final sum = hours.fold(0, (a, b) => a + b);
          return StepDay(
            DateTime(today.year, today.month, today.day - i),
            hours,
            sum * 0.72,
          );
        }(),
    ];
  }

  static ModuleData _moduleData(
    DateTime now,
    List<Module> enabled,
    String lang,
  ) {
    final today = dateOnly(now);
    DateTime ago(int d) => DateTime(today.year, today.month, today.day - d);
    Map<String, int> log(List<int> v) => {
      for (final (i, n) in v.reversed.indexed)
        if (n > 0) dayKey(ago(i)): n,
    };
    return ModuleData(
      enabled: enabled,
      moveLog: log([4, 5, 2, 0, 1, 6, 3]),
      eyesLog: log([6, 8, 5, 0, 0, 9, 5]),
      breathLog: log([3, 0, 5, 3, 0, 3, 5]),
      weights: [
        for (final (i, kg) in [
          74.8,
          74.6,
          74.9,
          74.2,
          74.0,
          73.6,
          73.7,
          73.1,
          72.9,
          72.4,
        ].indexed)
          WeightEntry(ago((9 - i) * 4), kg),
      ],
      targetKg: 70,
      vitamins: [
        Vitamin(
          id: 1,
          name: lang == 'tr' ? 'D vitamini' : 'Vitamin D',
          minutes: 9 * 60,
        ),
        Vitamin(
          id: 2,
          name: lang == 'tr' ? 'Magnezyum' : 'Magnesium',
          minutes: 21 * 60 + 30,
        ),
      ],
      taken: {
        for (var i = 0; i < 7; i++) dayKey(ago(i)): i == 0 ? {1} : {1, 2},
      },
      fastStart: now.subtract(const Duration(hours: 11, minutes: 12)),
      fasts: [
        for (var i = 3; i > 0; i--)
          Fast(
            ago(i).subtract(const Duration(hours: 3)),
            ago(i).add(Duration(hours: 13, minutes: i * 11)),
          ),
      ],
    );
  }

  /// What the AI answered for the week that contains [day].
  void addAnalysis(Span span, DateTime day, String lang, {bool byAi = true}) {
    final tr = lang == 'tr';
    // ignore: invalid_use_of_visible_for_testing_member
    analysis.debugSet(
      Period.around(span, day),
      Analysis(
        headline: tr
            ? 'Sabahların güçlü, akşamların kuru geçiyor'
            : 'Strong mornings, dry evenings',
        summary: tr
            ? 'Günün yarısını öğlene kadar bitiriyorsun. Saat 17.00\'den sonra ise ortalama yalnızca 180 ml içiyorsun ve hedefi kaçırdığın günlerin hepsi bu yüzden.'
            : 'You finish half of the day by noon. After 5 pm you drink only 180 ml on average, and every missed goal traces back to that.',
        findings: [
          Finding(
            FindingKind.strength,
            tr ? 'İlk bardak erken geliyor' : 'The first glass comes early',
            tr
                ? 'Uyandıktan ortalama 35 dakika sonra içiyorsun. Geçen haftadan 20 dakika daha erken.'
                : 'On average 35 minutes after waking, 20 minutes earlier than last week.',
          ),
          Finding(
            FindingKind.pattern,
            tr ? 'Salı günleri geride kalıyorsun' : 'Tuesdays fall behind',
            tr
                ? 'Son dört salının üçünde hedefin altında kaldın.'
                : 'Three of the last four Tuesdays ended below your goal.',
          ),
          Finding(
            FindingKind.risk,
            tr ? 'Akşam uzun boşluk' : 'A long gap in the evening',
            tr
                ? '17.00 ile yatma saati arasında ortalama 4 saat hiç içmiyorsun.'
                : 'Between 5 pm and bedtime you go four hours without a drink on average.',
          ),
        ],
        outlook: tr
            ? 'Bu hafta saat 18.00 ve 20.00\'ye birer bardak ekle. Yalnızca bu ikisi, haftanın altı gününde hedefe yeter.'
            : 'Add one glass at 6 pm and one at 8 pm. Those two alone would have been enough on six of seven days.',
        advice: const [PlanAdvice(), QuietAdvice(60)],
        byAi: byAi,
        createdAt: appNow(),
      ),
    );
  }

  static DayLog _day(DateTime date, int total, Random random) {
    var left = total;
    final entries = <DrinkEntry>[];
    // Mostly mornings and afternoons; evenings run dry.
    const hours = [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 19, 21];
    for (final hour in hours) {
      if (left <= 0) break;
      final ml = min(left, random.nextInt(4) == 0 ? 330 : 250);
      entries.add(
        DrinkEntry(
          DateTime(date.year, date.month, date.day, hour, random.nextInt(59)),
          ml,
        ),
      );
      left -= ml;
    }
    if (left > 0) {
      entries.add(
        DrinkEntry(DateTime(date.year, date.month, date.day, 20), left),
      );
    }
    entries.sort((a, b) => a.time.compareTo(b.time));
    return DayLog(date: date, goalMl: 2400, entries: entries);
  }

  Widget wrap(
    Widget home, {
    required Locale locale,
    bool dark = false,
    Key? key,
  }) => MultiProvider(
    key: key,
    providers: [
      ChangeNotifierProvider.value(value: app),
      ChangeNotifierProvider.value(value: modules),
      ChangeNotifierProvider.value(value: analysis),
      ChangeNotifierProvider.value(value: premium),
      ChangeNotifierProvider.value(value: weather),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: home,
    ),
  );
}

const phoneRatio = 2.625;

/// Sets the test view up as a 411 x 891 dp phone.
void usePhone(WidgetTester tester) {
  const padding = FakeViewPadding(
    top: 28 * phoneRatio,
    bottom: 16 * phoneRatio,
  );
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = phoneRatio
    ..padding = padding
    ..viewPadding = padding;
}

void mockPackageInfo() => TestDefaultBinaryMessengerBinding
    .instance
    .defaultBinaryMessenger
    .setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/package_info'),
      (call) async => {
        'appName': 'Daily Water Reminder',
        'packageName': 'com.alperencitak.remindertodrinkwaterapp',
        'version': '5.0.0',
        'buildNumber': '12',
        'buildSignature': '',
      },
    );
