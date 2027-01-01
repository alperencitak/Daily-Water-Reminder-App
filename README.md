Daily Water Reminder is an open source app that makes drinking water a habit. A little octopus called Bob lives in the water on the home screen. In the morning there is hardly any; it rises as you drink and is full when you reach your goal. Behind that sits a calm, complete tracker with reminders, weekly and monthly analysis and optional extras.

It is written in **Flutter** (before version 4.0 in Jetpack Compose). It keeps the same package name, so it updates the existing Play Store app in place and carries over the user's data.

![Store screenshot: the home screen](store/screenshots/en/01_home.png)

## **Key Features**

**Today**
- One tap logs your usual glass; other sizes, undo, and adding or fixing drinks on past days
- Whether you are ahead or behind for this time of day, and when you will reach the goal at this pace
- A daily goal from weight and activity, and a card that shows what today's goal is made of
- A warning when it gets too much in an hour

**A goal that fits the day**
- One-off extras for today: a hot day, a flight, an unplanned run
- With Plus the goal adapts by itself: to a weekly plan of regular activities (with a reminder before and after if they have a time), to steps above 5,000 (steps of planned walks are not counted twice) and to heat

**Reminders**
- More than 60 funny ones, or a plain or a coaching tone
- Only between waking up and bedtime; they stop at the goal, skip a slot right after a drink and can be paused
- Log or snooze straight from the notification
- To the minute if the user wants it: this needs Android's exact alarm permission, which the switch asks for

**Analysis**
- Week and month: days, averages, time of day, streak and a score, worked out on the phone
- With AI: a written analysis whose suggestions apply with one tap, a drinking plan for your day, and measuring a glass from a photo. Free users get each of them once a month, Plus members every day

**Features** (off until the user turns them on)
- Steps with distance, movement breaks with an illustrated routine, eye breaks
- Breathing exercises, weight, vitamins and an intermittent fasting timer: the basics are free, the rest comes with Plus

**Around it**
- A home screen widget with a one-tap button, CSV export, light and dark themes, ml and fl oz, English and Turkish (follows the phone or is picked in the settings)

## **How it is built**

| Folder | What is in it |
| --- | --- |
| `lib/data` | Models, storage, statistics, the goal and what raises it, the pace of the day |
| `lib/ai` | The AI client, the analysis, and the rules used without a server |
| `lib/modules` | The optional features and the step source |
| `lib/state` | `ChangeNotifier`s the screens listen to |
| `lib/services` | Notifications, background work, home screen widget |
| `lib/ui` | The screens; the water and the exercise figures are drawn in code, Bob the octopus is a set of rendered clips |
| `lib/content` | Reminder texts and number formats |
| `shaders` | Water light and the ribbons of light behind cards |
| `server` | The backend for the AI and the subscription, see [server/README.md](server/README.md) |
| `test`, `tool` | Tests, and tools that render screens and store images without a device |

Steps come from the Recording API of Google Play services, which counts on the phone without an account (`StepRecorder.kt`).

Main packages: provider, shared_preferences, flutter_local_notifications, workmanager, home_widget, in_app_purchase, google_mobile_ads (with UMP consent).

## **Development**

Needs Flutter 3.47 or newer.

```bash
flutter run                                    # everything except the AI, weather included
flutter run -t tool/demo.dart                  # the same with five weeks of sample history
flutter test test                              # unit and widget tests
flutter test tool/preview                      # renders the screens to build/preview
flutter test -j 4 tool/store                   # renders the store images to build/store/
python tool/store/pack.py <folder>             # sorts them for Google Play and the App Store
flutter test tool/icon/icon_test.dart          # draws the app icon, then: python tool/icon/pack.py
```

`tool/demo.dart` writes over the water log of the app on that device.

To try the AI features without a key or costs, start the backend with its mock as described in [server/README.md](server/README.md).

To see the screens of Plus members without a subscription, use the previews in `tool/preview` or add your account under *License testing* in Play Console.

## **Building a release**

1. Put your upload keystore details in `android/key.properties` (never commit it):
   ```properties
   storeFile=C:/path/to/upload-keystore.jks
   storePassword=...
   keyAlias=...
   keyPassword=...
   ```
2. Put the AdMob IDs in the same file, or provide them as Gradle properties:
   ```properties
   ADMOB_APP_ID=ca-app-pub-xxxxxxxxxxxxxxxx~yyyyyyyyyy
   ADMOB_AD_UNIT_ID=ca-app-pub-xxxxxxxxxxxxxxxx/zzzzzzzzzz
   ```
   Debug builds always use Google's test ads; a release build without `ADMOB_AD_UNIT_ID` shows no ads.
3. Bump `version:` in `pubspec.yaml` (`name+versionCode`), then:
   ```bash
   flutter build appbundle --release --dart-define=BOB_API_URL=https://your-worker-address
   ```
   The bundle is written to `build/app/outputs/bundle/release/app-release.aab`.

Before the first release with the step counter, fill in the health apps declaration in Play Console (it covers `ACTIVITY_RECOGNITION`) and mention steps, photos, the AI and the weather (the city the user picks is sent to MET Norway, together with the phone's IP address) in the privacy policy and the data safety form.
