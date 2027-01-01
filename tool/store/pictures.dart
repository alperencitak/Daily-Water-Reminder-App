// ignore_for_file: depend_on_referenced_packages
// Renders the app's real screens (no device or emulator) and composes the
// pictures for Google Play and the App Store from them.
//
//   flutter test -j 4 tool/store
//   python tool/store/pack.py <folder>
//
// Output goes to build/store/. The large pictures of Bob are in store/art/.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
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
import 'package:remindertodrinkwaterapp/ui/analysis/analysis_screen.dart';
import 'package:remindertodrinkwaterapp/ui/analysis/plan_page.dart';
import 'package:remindertodrinkwaterapp/ui/analysis/report_page.dart';
import 'package:remindertodrinkwaterapp/ui/features/breath_page.dart';
import 'package:remindertodrinkwaterapp/ui/features/break_page.dart';
import 'package:remindertodrinkwaterapp/ui/features/fasting_page.dart';
import 'package:remindertodrinkwaterapp/ui/goal/week_page.dart';
import 'package:remindertodrinkwaterapp/ui/settings/reminders_page.dart';
import 'package:remindertodrinkwaterapp/ui/shell.dart';
import 'package:remindertodrinkwaterapp/ui/tank/live_tank.dart';
import 'package:remindertodrinkwaterapp/ui/theme.dart';
import 'package:remindertodrinkwaterapp/ui/widgets/aurora.dart';
import 'package:remindertodrinkwaterapp/ui/widgets/nav_bar.dart';

import '../preview/common.dart';
import '../preview/sample.dart';

const _today = 0, _analysis = 1, _features = 2;

const _ink = Sea.ink;

/// What a set of pictures is for.
enum Device {
  android(
    'android',
    'phone',
    slide: Size(1440, 2560),
    screen: Size(1080, 2340),
    ratio: phoneRatio,
    insets: (28, 16),
    across: 0.80,
    round: 0.074,
    text: 0.086,
  ),
  androidTablet(
    'android',
    'tablet',
    slide: Size(1620, 2880),
    screen: Size(1600, 2560),
    ratio: 2.2,
    insets: (30, 16),
    across: 0.84,
    round: 0.034,
    text: 0.074,
  ),
  iphone(
    'ios',
    'iphone-6.9',
    slide: Size(1320, 2868),
    screen: Size(1320, 2868),
    ratio: 3,
    insets: (62, 30),
    across: 0.83,
    round: 0.115,
    text: 0.090,
  ),
  ipad(
    'ios',
    'ipad-13',
    slide: Size(2064, 2752),
    screen: Size(1488, 2266),
    ratio: 2,
    insets: (28, 20),
    across: 0.76,
    round: 0.028,
    text: 0.066,
  );

  const Device(
    this.store,
    this.folder, {
    required this.slide,
    required this.screen,
    required this.ratio,
    required this.insets,
    required this.across,
    required this.round,
    required this.text,
  });

  final String store;
  final String folder;
  final Size slide;
  final Size screen;
  final double ratio;

  /// Kept free at the top and the bottom of the screen.
  final (double, double) insets;

  /// Width of the screen on the slide, the radius of its corners and the size
  /// of the headline, as shares of the width.
  final double across;
  final double round;
  final double text;

  bool get isApple => store == 'ios';
  bool get isTablet => this == androidTablet || this == ipad;
}

/// Large pictures of Bob. Sizes are in units of his model; see Perch in the app
/// for [edge] and [corner].
enum _Art {
  huga(Size(2.398, 2.262), edge: 1.444, corner: 0.412),
  hugi(Size(2.398, 2.262), edge: 1.444, corner: 0.412),
  hugt(Size(2.398, 2.262), edge: 1.444, corner: 0.412),
  sit(Size(2.814, 2.500), edge: 1.640),
  lie(Size(2.701, 2.104), edge: 1.306),
  peek(Size(1.865, 1.594), edge: 1.165),
  wave(Size(2.475, 2.297)),
  cheer(Size(2.166, 2.289)),
  toast(Size(2.873, 2.492), edge: 1.632);

  const _Art(this.size, {this.edge = 0, this.corner = 0});

  final Size size;
  final double edge;
  final double corner;

  static final _images = <_Art, ui.Image>{};
  ui.Image get image => _images[this]!;
}

late final ui.Image _icon;

Future<ui.Image> _decode(String path) async {
  final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
  return (await codec.getNextFrame()).image;
}

/// Renders the pictures for [device] in both languages.
void storePictures(Device device) {
  setUpAll(() async {
    await loadPreviewFonts();
    for (final art in _Art.values) {
      _Art._images[art] = await _decode('store/art/bob_${art.name}.webp');
    }
    _icon = await _decode('store/icon-512.png');
  });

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
    testWidgets('${device.name} $lang', (tester) async {
      // flutter_test draws shadows as hard-edged bands unless this is off;
      // it has to be put back before the test ends.
      debugDisableShadows = false;
      if (device.isApple) {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      }
      await _set(tester, device, lang);
      if (device == Device.android) {
        await _compose(
          tester,
          'build/store/android/$lang/feature-graphic.png',
          const Size(1024, 500),
          _FeatureGraphic(copy: _Copy(lang)),
        );
      }
      tester.view.reset();
      debugDisableShadows = true;
      debugDefaultTargetPlatformOverride = null;
    });
  }
}

/// All pictures of one device. Plus can't be bought on iOS and steps aren't
/// counted there, so neither is shown in the App Store.
Future<void> _set(WidgetTester tester, Device device, String lang) async {
  final copy = _Copy(lang);
  final now = DateTime(2026, 11, 12, 14, 20);
  final apple = device.isApple;

  Future<ui.Image> shot({
    int tab = _today,
    int hour = 14,
    double share = 0.62,
    bool dark = false,
    bool lightBar = false,
    double scroll = 0,
    Widget? page,
    List<Module> modules = const [Module.move],
    Future<void> Function(Sample sample)? act,
  }) => _shot(
    tester,
    device: device,
    lang: lang,
    tab: tab,
    now: DateTime(now.year, now.month, now.day, hour, 20),
    share: share,
    dark: dark,
    lightBar: lightBar || dark,
    scroll: scroll,
    page: page,
    modules: modules,
    act: act,
  );

  final home = await shot(share: 0.8, hour: 17);
  final analysis = await shot(
    page: ReportPage(period: Period.around(Span.week, now)),
    act: (s) async => s.addAnalysis(Span.week, now, lang),
  );
  final plan = await shot(
    page: const PlanPage(),
    act: (_) => _makePlan(tester, lang),
  );
  final slides = <(String, String, _Look, ui.Image, _Art?)>[
    ('home', copy.home, _Look.water, home, null),
    (
      'reminders',
      copy.reminders,
      _Look.light,
      await shot(page: const RemindersPage(), hour: 12),
      _Art.peek,
    ),
    if (!apple)
      (
        'week',
        copy.week,
        _Look.aurora,
        await shot(page: const WeekPage(), act: (s) => _heat(s, now)),
        device.isTablet ? _Art.hugt : _Art.huga,
      ),
    ('analysis', copy.analysis, _Look.light, analysis, _Art.sit),
    ('plan', copy.plan, _Look.aurora, plan, _Art.toast),
    if (apple)
      (
        'history',
        copy.history,
        _Look.light,
        await shot(tab: _analysis, scroll: 540),
        device.isTablet ? _Art.hugt : _Art.hugi,
      ),
    if (!apple)
      (
        'features',
        copy.features,
        _Look.light,
        await shot(tab: _features, modules: Module.values),
        _Art.wave,
      ),
    (
      'break',
      copy.moves,
      _Look.aurora,
      await shot(page: const BreakPage(Module.move), modules: Module.values),
      _Art.cheer,
    ),
    if (apple) ...[
      (
        'breathing',
        copy.breath,
        _Look.light,
        await shot(
          page: BreathPlayer(rhythm: rhythms.first, minutes: 1),
          modules: Module.values,
          lightBar: true,
          // Breathed in almost all the way.
          act: (_) async {
            for (var i = 0; i < 30; i++) {
              await tester.pump(const Duration(milliseconds: 40));
            }
          },
        ),
        _Art.wave,
      ),
      (
        'fasting',
        copy.fasting,
        _Look.aurora,
        await shot(page: const FastingPage(), modules: Module.values),
        null,
      ),
    ],
    (
      'dark',
      copy.dark,
      _Look.night,
      await shot(hour: 19, share: 0.9, dark: true),
      _Art.lie,
    ),
  ];
  for (final (i, (name, headline, look, image, art)) in slides.indexed) {
    await _compose(
      tester,
      'build/store/${device.store}/$lang/${device.folder}/0${i + 1}_$name.png',
      device.slide,
      _Slide(
        device: device,
        headline: headline,
        look: look,
        image: image,
        art: art,
        overlay: art == _Art.peek
            ? _NotificationCard(lang: lang, apple: apple)
            : null,
      ),
    );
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
  required Device device,
  required String lang,
  required int tab,
  required DateTime now,
  required double share,
  required bool dark,
  required bool lightBar,
  required double scroll,
  required Widget? page,
  required List<Module> modules,
  required Future<void> Function(Sample sample)? act,
}) async {
  final insets = FakeViewPadding(
    top: device.insets.$1 * device.ratio,
    bottom: device.insets.$2 * device.ratio,
  );
  tester.view
    ..physicalSize = device.screen
    ..devicePixelRatio = device.ratio
    ..padding = insets
    ..viewPadding = insets;
  final sample = await Sample.create(
    now: now,
    share: share,
    name: lang == 'tr' ? 'Deniz' : 'Emma',
    // The card for Plus is left out as well.
    plus: !device.isApple || (page == null && tab == _today),
    enabled: modules,
    week: device.isApple ? const [] : sampleWeek,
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
          _StatusBar(device: device, now: now, lang: lang, light: lightBar),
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
  if (scroll > 0) {
    final position = tester
        .stateList<ScrollableState>(
          find.descendant(
            of: find.byType(AnalysisScreen),
            matching: find.byType(Scrollable),
          ),
        )
        .first
        .position;
    position.jumpTo(min(scroll, position.maxScrollExtent));
    await frames(4);
  }
  final image = await capture(tester, key, device.ratio);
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
    required this.device,
    required this.now,
    required this.lang,
    required this.light,
  });

  final Device device;
  final DateTime now;
  final String lang;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final ink = light ? const Color(0xFFF1F4F9) : _ink;
    final island = device == Device.iphone;
    final clock = Text(
      DateFormat.Hm(lang).format(now),
      style: geist(island ? 17 : 13, 600, color: ink),
    );
    final signs = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final icon in [
          if (device != Device.ipad) Icons.signal_cellular_alt_rounded,
          Icons.wifi_rounded,
          Icons.battery_full_rounded,
        ])
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: device.isApple && icon == Icons.battery_full_rounded
                ? RotatedBox(
                    quarterTurns: 1,
                    child: Icon(icon, size: island ? 21 : 18, color: ink),
                  )
                : Icon(icon, size: island ? 18 : 15, color: ink),
          ),
      ],
    );
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: island ? 59 : 30,
      child: Directionality(
        textDirection: ui.TextDirection.ltr,
        child: island
            ? Stack(
                children: [
                  Positioned(
                    top: 14,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        width: 124,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 21,
                    left: 0,
                    width: 158,
                    child: Center(child: clock),
                  ),
                  Positioned(
                    top: 21,
                    right: 0,
                    width: 158,
                    child: Center(child: signs),
                  ),
                ],
              )
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                child: Row(children: [clock, const Spacer(), signs]),
              ),
      ),
    );
  }
}

/// The screen of the app: in a device for the App Store, without one for Google
/// Play, which asks for pictures without devices.
class _Screen extends StatelessWidget {
  const _Screen({required this.device, required this.image});

  final Device device;
  final ui.Image image;

  /// Around the screen.
  static double border(Device device) =>
      device.slide.width * (device.isApple ? 0.0135 : 0.006);

  @override
  Widget build(BuildContext context) {
    final width = device.slide.width * device.across;
    final radius = width * device.round;
    final edge = border(device);
    return Container(
      padding: EdgeInsets.all(edge),
      decoration: BoxDecoration(
        color: device.isApple ? const Color(0xFF070A10) : Colors.white,
        borderRadius: BorderRadius.circular(radius + edge),
        border: device.isApple
            ? Border.all(color: const Color(0xFF4A5568), width: 3)
            : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x40052A4D),
            blurRadius: 110,
            offset: Offset(0, 50),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: RawImage(
          image: image,
          width: width,
          height: width * device.screen.height / device.screen.width,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}

enum _Look { water, aurora, light, night }

class _Slide extends StatelessWidget {
  const _Slide({
    required this.device,
    required this.headline,
    required this.look,
    required this.image,
    this.art,
    this.overlay,
  });

  final Device device;
  final String headline;
  final _Look look;
  final ui.Image image;
  final _Art? art;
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
    final Size(:width, :height) = device.slide;
    final screen = width * device.across + 2 * _Screen.border(device);
    final left = (width - screen) / 2;
    final size = width * device.text;
    final headTop = height * (device == Device.iphone ? 0.050 : 0.042);
    // One unit of Bob's model in pixels.
    final unit = width * (device.isTablet ? 0.150 : 0.165);
    final top = headTop + size * 2 * 1.08 + unit * 1.62;

    // [x] is his middle.
    Widget bob(_Art art, double x, double y, [double scale = 1]) => Positioned(
      left: x - art.size.width * unit * scale / 2,
      top: y,
      width: art.size.width * unit * scale,
      height: art.size.height * unit * scale,
      child: RawImage(
        image: art.image,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.high,
      ),
    );
    final noteTop = height * (device.isTablet ? 0.66 : 0.80);
    final noteSide = width * (device.isTablet ? 0.14 : 0.045);

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(
          child: switch (look) {
            _Look.water => const LiveTank(level: 0.80, showsBob: false),
            _Look.aurora => const Aurora(
              radius: 0,
              padding: EdgeInsets.zero,
              child: SizedBox.expand(),
            ),
            _Look.light => fade(const [Color(0xFFF6FBFF), Color(0xFFAEDFFB)]),
            _Look.night => fade(const [Color(0xFF0A2238), Color(0xFF04101C)]),
          },
        ),
        Positioned(
          top: headTop,
          left: width * 0.04,
          right: width * 0.04,
          child: Text(
            headline,
            textAlign: TextAlign.center,
            style: geist(
              size,
              650,
              color: look == _Look.light || look == _Look.water
                  ? _ink
                  : Colors.white,
              height: 1.08,
            ),
          ),
        ),
        // Those without an edge of their own look out from behind the screen.
        if (art case final art? when art.edge == 0)
          bob(art, left + screen * 0.74, top - unit * 1.50),
        Positioned(
          top: top,
          left: left,
          child: _Screen(device: device, image: image),
        ),
        if (art case final art? when art.edge > 0 && overlay == null)
          bob(
            art,
            switch (art) {
              _Art.huga || _Art.hugi || _Art.hugt =>
                left + screen - (art.size.width / 2 - art.corner) * unit,
              _ => left + screen * 0.72,
            },
            top - art.edge * unit * min(1, 1.5 / art.edge),
            min(1, 1.5 / art.edge),
          ),
        if (overlay != null) ...[
          Positioned(
            top: noteTop,
            left: noteSide,
            right: noteSide,
            child: FittedBox(child: SizedBox(width: 992, child: overlay)),
          ),
          bob(
            art!,
            width * (device.isApple ? 0.60 : 0.70),
            noteTop - art!.edge * unit,
          ),
        ],
      ],
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.lang, required this.apple});

  final String lang;
  final bool apple;

  @override
  Widget build(BuildContext context) {
    final l10n = lookupAppLocalizations(Locale(lang));
    const muted = Color(0xFF5A687A);
    const accent = Color(0xFF0A6CB6);
    final now = lang == 'tr' ? 'şimdi' : 'now';
    Widget icon(double size) => ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.23),
      child: RawImage(
        image: _icon,
        width: size,
        height: size,
        filterQuality: FilterQuality.high,
      ),
    );
    final title = Text(l10n.notifTitle, style: geist(42, 650, color: _ink));
    final body = Text(
      _Copy(lang).joke,
      style: geist(36, 400, color: _ink, height: 1.3),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(40, 38, 44, 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(60),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66052A4D),
            blurRadius: 80,
            offset: Offset(0, 34),
          ),
        ],
      ),
      child: apple
          ? Row(
              children: [
                icon(112),
                const SizedBox(width: 32),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: title),
                          Text(now, style: geist(31, 400, color: muted)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      body,
                    ],
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    icon(44),
                    const SizedBox(width: 16),
                    Text(
                      '${l10n.appTitle}  ·  $now',
                      style: geist(29, 500, color: muted),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                title,
                const SizedBox(height: 8),
                body,
                const SizedBox(height: 26),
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
        // Bob has his own place here, clear of the writing.
        child: LiveTank(level: 1, showsBob: false),
      ),
      Positioned(
        right: 26,
        top: 34,
        height: 432,
        child: RawImage(
          image: _Art.wave.image,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
      ),
      Positioned(
        left: 64,
        top: 148,
        width: 520,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(copy.title, style: geist(70, 600, color: _ink, height: 1.04)),
            const SizedBox(height: 18),
            Text(copy.tagline, style: geist(27, 500, color: _ink, height: 1.3)),
          ],
        ),
      ),
    ],
  );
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
  String get history =>
      _tr ? 'Alışkanlığını\nbir bakışta gör' : 'See your habit\nat a glance';
  String get moves =>
      _tr ? 'İki dakikalık\nhareket molası' : 'Two-minute\nmovement breaks';
  String get breath =>
      _tr ? 'Bir nefeslik\nmola ver' : 'Take a moment\nto breathe';
  String get fasting => _tr
      ? 'Oruç sayacı,\nsu hep serbest'
      : 'Fasting timer,\nwater always fine';
  String get joke => _tr
      ? 'Bob su seviyesine baktı. Sonra dönüp sana baktı.'
      : 'Bob checked the water level. Then he looked at you.';
  String get title => _tr ? 'Günlük Su\nHatırlatıcı' : 'Daily Water\nReminder';
  String get tagline => _tr
      ? 'Hatırlatır, analiz eder, alışkanlığa dönüştürür'
      : 'Reminds you and shows your patterns';
}
