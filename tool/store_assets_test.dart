// ignore_for_file: depend_on_referenced_packages
// Renders the app's real screens (no device or emulator) and composes the
// Google Play listing graphics from them.
//
//   flutter test tool/store_assets_test.dart
//
// Output goes to store/screenshots/<lang>/ and store/feature-graphic/.
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remindertodrinkwaterapp/ai/period.dart';
import 'package:remindertodrinkwaterapp/data/places.dart';
import 'package:remindertodrinkwaterapp/data/water_repository.dart';
import 'package:remindertodrinkwaterapp/l10n/app_localizations.dart';
import 'package:remindertodrinkwaterapp/modules/module.dart';
import 'package:remindertodrinkwaterapp/ui/analysis/plan_page.dart';
import 'package:remindertodrinkwaterapp/ui/analysis/report_page.dart';
import 'package:remindertodrinkwaterapp/ui/goal/week_page.dart';
import 'package:remindertodrinkwaterapp/ui/shell.dart';
import 'package:remindertodrinkwaterapp/ui/tank/fish_painter.dart';
import 'package:remindertodrinkwaterapp/ui/tank/live_tank.dart';
import 'package:remindertodrinkwaterapp/ui/tank/swimmer.dart';
import 'package:remindertodrinkwaterapp/ui/theme.dart';
import 'package:remindertodrinkwaterapp/ui/widgets/aurora.dart';
import 'package:remindertodrinkwaterapp/ui/widgets/nav_bar.dart';

import 'preview/common.dart';
import 'preview/sample.dart';

const _screen = Size(1080, 2340);
const _slide = Size(1080, 1920);

const _today = 0, _features = 2;

const _ink = Color(0xFF0C1421);

void main() {
  setUpAll(loadPreviewFonts);

  setUp(() {
    mockPackageInfo();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    // No ad unit: the pictures show the app without a banner.
    messenger.setMockMethodCallHandler(
      const MethodChannel('dwr/native'),
      (call) async => call.method == 'adUnitId' ? '' : null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('home_widget'),
      (call) async => true,
    );
  });

  for (final lang in ['tr', 'en']) {
    testWidgets('store assets ($lang)', (tester) async {
      // flutter_test draws shadows as hard-edged bands unless this is off;
      // it has to be put back before the test ends.
      debugDisableShadows = false;
      final copy = _Copy(lang);
      final now = DateTime(2026, 11, 12, 14, 20);

      Future<ui.Image> shot({
        int tab = _today,
        int hour = 14,
        double share = 0.62,
        bool dark = false,
        Widget? page,
        List<Module> modules = const [Module.steps, Module.move],
        Future<void> Function(Sample sample)? act,
      }) => _shot(
        tester,
        lang: lang,
        tab: tab,
        now: DateTime(now.year, now.month, now.day, hour, 20),
        share: share,
        dark: dark,
        page: page,
        modules: modules,
        act: act,
      );

      final home = await shot(share: 0.8, hour: 17);
      final slides = [
        ('01_home', copy.home, _Look.aurora, home, null),
        (
          '02_week',
          copy.week,
          _Look.light,
          await shot(page: const WeekPage(), act: (s) => _heat(s, now)),
          null,
        ),
        (
          '03_analysis',
          copy.analysis,
          _Look.aurora,
          await shot(
            page: ReportPage(period: Period.around(Span.week, now)),
            act: (s) async => s.addAnalysis(Span.week, now, lang),
          ),
          null,
        ),
        (
          '04_reminders',
          copy.reminders,
          _Look.light,
          await shot(share: 0.5, hour: 12),
          _NotificationCard(lang: lang),
        ),
        (
          '05_features',
          copy.features,
          _Look.aurora,
          await shot(tab: _features, modules: Module.values),
          null,
        ),
        (
          '06_dark',
          copy.dark,
          _Look.night,
          await shot(hour: 21, share: 0.6, dark: true),
          null,
        ),
        (
          '07_plan',
          copy.plan,
          _Look.light,
          await shot(
            page: const PlanPage(),
            act: (_) => _makePlan(tester, lang),
          ),
          null,
        ),
      ];
      for (final (name, headline, look, image, overlay) in slides) {
        await _compose(
          tester,
          'store/screenshots/$lang/$name.png',
          _slide,
          _Slide(
            headline: headline,
            look: look,
            image: image,
            overlay: overlay,
          ),
        );
      }
      await _compose(
        tester,
        'store/feature-graphic/feature_$lang.png',
        const Size(1024, 500),
        _FeatureGraphic(copy: copy),
      );
      tester.view.reset();
      debugDisableShadows = true;
    });
  }
}

/// A warm day, so the page has something to show for it.
Future<void> _heat(Sample s, DateTime now) async {
  // ignore: invalid_use_of_visible_for_testing_member
  s.weather.debugSet(Forecast(date: now, maxCelsius: 31, fetchedAt: now));
  await s.app.updateSettings(s.app.settings.copyWith(heatRaisesGoal: true));
  await s.app.heatChanged(31);
}

/// Asks for a plan. The answer below stands in for the server.
Future<void> _makePlan(WidgetTester tester, String lang) async {
  final l10n = lookupAppLocalizations(Locale(lang));
  await tester.tap(find.text(l10n.planCreate));
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 40));
  }
}

http.Client _server(String lang) => MockClient((request) async {
  final tr = lang == 'tr';
  final body = request.url.path == '/v1/session'
      ? {'token': 't', 'remaining': 3, 'expires_at': 4102444800}
      : {
          'remaining': 2,
          'summary': tr
              ? 'Sabah ritmin korunuyor, eksik kalan suyu akşamüstüne taşıyor. Yatmadan önceki iki saat boş.'
              : 'Keeps your morning rhythm and moves the missing water to late afternoon. The last two hours stay free.',
          'slots': [
            for (final (time, ml, noteTr, noteEn) in const [
              ('07:45', 300, 'Uyanır uyanmaz', 'Right after waking up'),
              ('09:15', 250, 'Güne başlarken', 'As work starts'),
              ('10:45', 250, 'Kahve molasında', 'With the coffee break'),
              ('12:30', 300, 'Öğle yemeğiyle', 'With lunch'),
              ('14:30', 250, 'Toplantıdan önce', 'Before the meeting'),
              ('16:15', 300, 'En kurak saatin', 'Your driest hour'),
              ('18:00', 400, 'Spordan sonra', 'After your workout'),
              ('19:45', 350, 'Akşam yemeğiyle', 'With dinner'),
            ])
              {'time': time, 'ml': ml, 'note': tr ? noteTr : noteEn},
          ],
        };
  return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
});

/// One screen of the real app, as it looks on a phone.
Future<ui.Image> _shot(
  WidgetTester tester, {
  required String lang,
  required int tab,
  required DateTime now,
  required double share,
  required bool dark,
  required Widget? page,
  required List<Module> modules,
  required Future<void> Function(Sample sample)? act,
}) async {
  usePhone(tester);
  tester.view.physicalSize = _screen;
  final sample = await Sample.create(
    now: now,
    share: share,
    name: lang == 'tr' ? 'Deniz' : 'Emma',
    plus: true,
    enabled: modules,
    week: sampleWeek,
    lang: lang,
    aiHttp: _server(lang),
  );
  final repo = WaterRepository();
  await repo.setFlag(WaterRepository.permissionAskedKey, true);
  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: Stack(
        textDirection: ui.TextDirection.ltr,
        children: [
          sample.wrap(
            page ?? AppRoot(repo: repo, greeting: Greeting.none),
            locale: Locale(lang),
            dark: dark,
          ),
          _StatusBar(now: now, lang: lang, light: dark),
        ],
      ),
    ),
  );
  Future<void> frames(int count) async {
    for (var i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 40));
    }
  }

  await frames(4);
  if (page == null) {
    tester.widget<NavBar>(find.byType(NavBar)).onChanged(tab);
    await tester.pump();
  }
  // Lets assets such as shaders load.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await act?.call(sample);
  await frames(90);
  final image = await capture(tester, key, phoneRatio);
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 12));
  return image;
}

Future<void> _compose(
  WidgetTester tester,
  String path,
  Size size,
  Widget child,
) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding.zero
    ..viewPadding = FakeViewPadding.zero;
  final key = GlobalKey();
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(size: size),
      child: Directionality(
        textDirection: ui.TextDirection.ltr,
        child: RepaintBoundary(key: key, child: child),
      ),
    ),
  );
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 40));
  }
  await savePng(tester, await capture(tester, key, 1), path);
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({
    required this.now,
    required this.lang,
    required this.light,
  });

  final DateTime now;
  final String lang;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final ink = light ? const Color(0xFFF1F4F9) : _ink;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: 30,
      child: Directionality(
        textDirection: ui.TextDirection.ltr,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Row(
            children: [
              Text(
                DateFormat.Hm(lang).format(now),
                style: geist(13, 600, color: ink),
              ),
              const Spacer(),
              for (final icon in const [
                Icons.signal_cellular_alt_rounded,
                Icons.wifi_rounded,
                Icons.battery_full_rounded,
              ])
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Icon(icon, size: 15, color: ink),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Phone extends StatelessWidget {
  const _Phone({required this.image, required this.width});

  final ui.Image image;
  final double width;

  @override
  Widget build(BuildContext context) {
    final radius = width * 0.096;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF05080E),
        border: Border.all(color: const Color(0xFF3A4456), width: 3),
        borderRadius: BorderRadius.circular(radius + 15),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4D050D1E),
            blurRadius: 80,
            offset: Offset(0, 40),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: RawImage(
          image: image,
          width: width,
          height: width * _screen.height / _screen.width,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}

enum _Look { aurora, light, night }

class _Slide extends StatelessWidget {
  const _Slide({
    required this.headline,
    required this.look,
    required this.image,
    this.overlay,
  });

  final String headline;
  final _Look look;
  final ui.Image image;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    Widget fade(List<Color> colors) => DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
    );
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(
          child: switch (look) {
            _Look.aurora => const Aurora(
              radius: 0,
              padding: EdgeInsets.zero,
              child: SizedBox.expand(),
            ),
            _Look.light => fade(const [Color(0xFFF7F9FC), Color(0xFFD7E4F4)]),
            _Look.night => fade(const [Color(0xFF0D1320), Color(0xFF05070C)]),
          },
        ),
        Positioned(
          top: 104,
          left: 60,
          right: 60,
          child: Text(
            headline,
            textAlign: TextAlign.center,
            style: geist(
              92,
              600,
              color: look == _Look.light ? _ink : Colors.white,
              height: 1.08,
            ),
          ),
        ),
        Positioned(
          top: 400,
          left: (_slide.width - 830 - 30) / 2,
          child: _Phone(image: image, width: 830),
        ),
        if (overlay != null)
          Positioned(top: 1500, left: 44, right: 44, child: overlay!),
      ],
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.lang});

  final String lang;

  @override
  Widget build(BuildContext context) {
    final l10n = lookupAppLocalizations(Locale(lang));
    const muted = Color(0xFF5A687A);
    const accent = Color(0xFF1763E5);
    return Container(
      padding: const EdgeInsets.fromLTRB(44, 36, 44, 38),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(56),
        boxShadow: const [
          BoxShadow(
            color: Color(0x73050D1E),
            blurRadius: 70,
            offset: Offset(0, 30),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l10n.appTitle}  ·  ${lang == 'tr' ? 'şimdi' : 'now'}',
            style: geist(29, 500, color: muted),
          ),
          const SizedBox(height: 14),
          Text(l10n.notifTitle, style: geist(44, 600, color: _ink)),
          const SizedBox(height: 8),
          Text(
            _Copy(lang).joke,
            style: geist(36, 400, color: _ink, height: 1.3),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Text(
                l10n.notifActionDrink('250 ml'),
                style: geist(34, 600, color: accent),
              ),
              const SizedBox(width: 60),
              Text(
                l10n.notifActionSnooze,
                style: geist(34, 600, color: accent),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureGraphic extends StatelessWidget {
  const _FeatureGraphic({required this.copy});

  final _Copy copy;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.hardEdge,
    children: [
      const Positioned.fill(
        // The fish of the tank itself is too small to see.
        child: LiveTank(level: 1, fishSize: 0.001),
      ),
      const Positioned.fill(child: CustomPaint(painter: _FishPicture())),
      Positioned(
        left: 64,
        top: 148,
        width: 520,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              copy.title,
              style: geist(70, 600, color: Colors.white, height: 1.04),
            ),
            const SizedBox(height: 18),
            Text(
              copy.tagline,
              style: geist(
                27,
                500,
                color: const Color(0xE6FFFFFF),
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _FishPicture extends CustomPainter {
  const _FishPicture();

  @override
  void paint(Canvas canvas, Size size) {
    (Swimmer()
          ..place(const Offset(722, 268))
          ..time = 1.4)
        .paint(canvas, FishPainter(FishStyle.of('ember').palette), 206);
  }

  @override
  bool shouldRepaint(_FishPicture old) => false;
}

class _Copy {
  const _Copy(this.lang);

  final String lang;
  bool get _tr => lang == 'tr';

  String get home =>
      _tr ? 'Sen içtikçe\nBob’un suyu dolar' : 'You drink,\nBob’s water rises';
  String get week =>
      _tr ? 'Spor gününde\nhedefin de artar' : 'Active day?\nYour goal adapts';
  String get analysis =>
      _tr ? 'Yapay zekâ haftanı\nanaliz etsin' : 'Your week,\nanalysed by AI';
  String get plan =>
      _tr ? 'Gününe göre\nbir su planı' : 'A water plan\nfor your day';
  String get reminders => _tr
      ? 'Güldüren, tam\nzamanında hatırlatma'
      : 'Reminders with\na sense of humour';
  String get features =>
      _tr ? 'İstediğini aç,\ngerisi kapalı' : 'Turn on only\nwhat you need';
  String get dark =>
      _tr ? 'Gece de\ngözünü yormaz' : 'Easy on the eyes\nat night';
  String get joke => _tr
      ? 'Bob su seviyesine baktı. Sonra dönüp sana baktı.'
      : 'Bob checked the water level. Then he looked at you.';
  String get title => _tr ? 'Günlük Su\nHatırlatıcı' : 'Daily Water\nReminder';
  String get tagline => _tr
      ? 'Hatırlatır, analiz eder, alışkanlığa dönüştürür'
      : 'Reminds you and shows your patterns';
}
