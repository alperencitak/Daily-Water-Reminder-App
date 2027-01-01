import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Water Reminder'**
  String get appTitle;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get navAnalysis;

  /// No description provided for @navFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get navFeatures;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @offLabel.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get offLabel;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @aiLabel.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get aiLabel;

  /// No description provided for @greetMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetMorning;

  /// No description provided for @greetAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetAfternoon;

  /// No description provided for @greetEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetEvening;

  /// No description provided for @greetNight.
  ///
  /// In en, this message translates to:
  /// **'Good night'**
  String get greetNight;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String streakDays(int count);

  /// No description provided for @notificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. Tap to allow them, so your reminders can reach you.'**
  String get notificationsBlocked;

  /// No description provided for @tankGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal {amount}'**
  String tankGoal(String amount);

  /// No description provided for @tankLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} to go'**
  String tankLeft(String amount);

  /// No description provided for @tankFirst.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the first glass'**
  String get tankFirst;

  /// No description provided for @tankGlasses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{About one glass} other{About {count} glasses}}'**
  String tankGlasses(int count);

  /// No description provided for @tankFull.
  ///
  /// In en, this message translates to:
  /// **'The tank is full'**
  String get tankFull;

  /// No description provided for @tankFullNote.
  ///
  /// In en, this message translates to:
  /// **'Anything more is up to you'**
  String get tankFullNote;

  /// No description provided for @tankSemantics.
  ///
  /// In en, this message translates to:
  /// **'You drank {total} today. Goal {goal}. {pace}. {title}. {note}.'**
  String tankSemantics(
    String total,
    String goal,
    String pace,
    String title,
    String note,
  );

  /// No description provided for @paceDone.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get paceDone;

  /// No description provided for @paceBehind.
  ///
  /// In en, this message translates to:
  /// **'{amount} behind'**
  String paceBehind(String amount);

  /// No description provided for @paceAhead.
  ///
  /// In en, this message translates to:
  /// **'{amount} ahead'**
  String paceAhead(String amount);

  /// No description provided for @paceOn.
  ///
  /// In en, this message translates to:
  /// **'Right on track'**
  String get paceOn;

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String durationHours(int hours);

  /// No description provided for @durationBoth.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationBoth(int hours, int minutes);

  /// No description provided for @added.
  ///
  /// In en, this message translates to:
  /// **'{amount} added'**
  String added(String amount);

  /// No description provided for @entryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get entryDeleted;

  /// No description provided for @slowDownTitle.
  ///
  /// In en, this message translates to:
  /// **'Slow down a little'**
  String get slowDownTitle;

  /// No description provided for @slowDownBody.
  ///
  /// In en, this message translates to:
  /// **'That is more than a litre within an hour, faster than your body can handle. Take a break before the next glass.'**
  String get slowDownBody;

  /// No description provided for @amountTitle.
  ///
  /// In en, this message translates to:
  /// **'How much did you drink?'**
  String get amountTitle;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @nowLabel.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get nowLabel;

  /// No description provided for @addAmount.
  ///
  /// In en, this message translates to:
  /// **'Add {amount}'**
  String addAmount(String amount);

  /// No description provided for @deleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteLabel;

  /// No description provided for @customAmount.
  ///
  /// In en, this message translates to:
  /// **'Other amount'**
  String get customAmount;

  /// No description provided for @otherAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter another amount'**
  String get otherAmount;

  /// No description provided for @flowTitle.
  ///
  /// In en, this message translates to:
  /// **'How your day flows'**
  String get flowTitle;

  /// No description provided for @flowDrunk.
  ///
  /// In en, this message translates to:
  /// **'You drank'**
  String get flowDrunk;

  /// No description provided for @flowPace.
  ///
  /// In en, this message translates to:
  /// **'Goal pace'**
  String get flowPace;

  /// No description provided for @logTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s log'**
  String get logTitle;

  /// No description provided for @logTitlePlain.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get logTitlePlain;

  /// No description provided for @noEntriesYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. The first glass is the easiest.'**
  String get noEntriesYet;

  /// No description provided for @goalToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal'**
  String get goalToday;

  /// No description provided for @goalHint.
  ///
  /// In en, this message translates to:
  /// **'A workout, hot weather or a long day? Raise your goal to match.'**
  String get goalHint;

  /// No description provided for @goalUsual.
  ///
  /// In en, this message translates to:
  /// **'Your usual goal'**
  String get goalUsual;

  /// No description provided for @goalCapped.
  ///
  /// In en, this message translates to:
  /// **'No more than {amount} is added to a day.'**
  String goalCapped(String amount);

  /// No description provided for @goalAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to today'**
  String get goalAdd;

  /// No description provided for @goalRaised.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal is now {amount}'**
  String goalRaised(String amount);

  /// No description provided for @extraPlanned.
  ///
  /// In en, this message translates to:
  /// **'From your weekly plan'**
  String get extraPlanned;

  /// No description provided for @extraOnce.
  ///
  /// In en, this message translates to:
  /// **'Today only'**
  String get extraOnce;

  /// No description provided for @extraSteps.
  ///
  /// In en, this message translates to:
  /// **'Your steps'**
  String get extraSteps;

  /// No description provided for @extraHeat.
  ///
  /// In en, this message translates to:
  /// **'Warm weather'**
  String get extraHeat;

  /// No description provided for @extraSkipped.
  ///
  /// In en, this message translates to:
  /// **'Not today'**
  String get extraSkipped;

  /// No description provided for @removeLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeLabel;

  /// No description provided for @onceTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s different today?'**
  String get onceTitle;

  /// No description provided for @onceBody.
  ///
  /// In en, this message translates to:
  /// **'This raises today\'s goal only.'**
  String get onceBody;

  /// No description provided for @onceAdd.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} to the goal'**
  String onceAdd(String amount);

  /// No description provided for @weekPlan.
  ///
  /// In en, this message translates to:
  /// **'Weekly plan'**
  String get weekPlan;

  /// No description provided for @weekEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'A goal that fits your week'**
  String get weekEmptyTitle;

  /// No description provided for @weekEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add what you do every week. The goal goes up by itself on those days.'**
  String get weekEmptyBody;

  /// No description provided for @weekActiveDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active day a week} other{{count} active days a week}}'**
  String weekActiveDays(int count);

  /// No description provided for @weekExtra.
  ///
  /// In en, this message translates to:
  /// **'Those days have a higher goal: {amount} more water a week in total.'**
  String weekExtra(String amount);

  /// No description provided for @weekActivities.
  ///
  /// In en, this message translates to:
  /// **'Your activities'**
  String get weekActivities;

  /// No description provided for @activityAdd.
  ///
  /// In en, this message translates to:
  /// **'Add an activity'**
  String get activityAdd;

  /// No description provided for @activityEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit activity'**
  String get activityEdit;

  /// No description provided for @activityDays.
  ///
  /// In en, this message translates to:
  /// **'Which days?'**
  String get activityDays;

  /// No description provided for @activityEffort.
  ///
  /// In en, this message translates to:
  /// **'How hard is it?'**
  String get activityEffort;

  /// No description provided for @effortEasy.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get effortEasy;

  /// No description provided for @effortMedium.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get effortMedium;

  /// No description provided for @effortHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get effortHard;

  /// No description provided for @activityTime.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get activityTime;

  /// No description provided for @activityTimeBody.
  ///
  /// In en, this message translates to:
  /// **'Get a reminder to drink before and after it.'**
  String get activityTimeBody;

  /// No description provided for @activityTimeVaries.
  ///
  /// In en, this message translates to:
  /// **'Varies'**
  String get activityTimeVaries;

  /// No description provided for @activityExtra.
  ///
  /// In en, this message translates to:
  /// **'Added to the goal of that day'**
  String get activityExtra;

  /// No description provided for @autoTitle.
  ///
  /// In en, this message translates to:
  /// **'Raise it automatically'**
  String get autoTitle;

  /// No description provided for @autoSteps.
  ///
  /// In en, this message translates to:
  /// **'Follow my steps'**
  String get autoSteps;

  /// No description provided for @autoStepsBody.
  ///
  /// In en, this message translates to:
  /// **'After {steps} steps, every 1,000 more add {amount}.'**
  String autoStepsBody(String steps, String amount);

  /// No description provided for @autoHeat.
  ///
  /// In en, this message translates to:
  /// **'Follow the weather'**
  String get autoHeat;

  /// No description provided for @autoHeatBody.
  ///
  /// In en, this message translates to:
  /// **'The goal goes up on days warmer than 24 °C (75 °F).'**
  String get autoHeatBody;

  /// No description provided for @heatToday.
  ///
  /// In en, this message translates to:
  /// **'Up to {degrees}° today'**
  String heatToday(String degrees);

  /// No description provided for @heatLoading.
  ///
  /// In en, this message translates to:
  /// **'Checking the forecast'**
  String get heatLoading;

  /// No description provided for @heatFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get the forecast. Tap to try again.'**
  String get heatFailed;

  /// No description provided for @heatCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get heatCity;

  /// No description provided for @heatCityBody.
  ///
  /// In en, this message translates to:
  /// **'Only the temperature of the city you pick is looked up. No location permission needed.'**
  String get heatCityBody;

  /// No description provided for @heatCityChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get heatCityChoose;

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search for a city'**
  String get searchCity;

  /// No description provided for @noCity.
  ///
  /// In en, this message translates to:
  /// **'No city with that name.'**
  String get noCity;

  /// No description provided for @weatherCredit.
  ///
  /// In en, this message translates to:
  /// **'Based on data from MET Norway'**
  String get weatherCredit;

  /// No description provided for @moreTitle.
  ///
  /// In en, this message translates to:
  /// **'More than water'**
  String get moreTitle;

  /// No description provided for @moreBody.
  ///
  /// In en, this message translates to:
  /// **'Step counter, movement breaks, eye breaks and more. Turn on what you like.'**
  String get moreBody;

  /// No description provided for @nextReminder.
  ///
  /// In en, this message translates to:
  /// **'Next reminder {time}'**
  String nextReminder(String time);

  /// No description provided for @reminderByPlan.
  ///
  /// In en, this message translates to:
  /// **'From your water plan'**
  String get reminderByPlan;

  /// No description provided for @reminderEvery.
  ///
  /// In en, this message translates to:
  /// **'Every {minutes} minutes'**
  String reminderEvery(int minutes);

  /// No description provided for @remindersOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off'**
  String get remindersOff;

  /// No description provided for @remindersOffBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to turn them on'**
  String get remindersOffBody;

  /// No description provided for @remindersPaused.
  ///
  /// In en, this message translates to:
  /// **'Reminders are paused'**
  String get remindersPaused;

  /// No description provided for @pausedUntil.
  ///
  /// In en, this message translates to:
  /// **'Back at {time}'**
  String pausedUntil(String time);

  /// No description provided for @pausedUntilTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Back tomorrow'**
  String get pausedUntilTomorrow;

  /// No description provided for @remindersDone.
  ///
  /// In en, this message translates to:
  /// **'That\'s it for today'**
  String get remindersDone;

  /// No description provided for @remindersDoneBody.
  ///
  /// In en, this message translates to:
  /// **'No more reminders'**
  String get remindersDoneBody;

  /// No description provided for @nextTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Next one tomorrow at {time}'**
  String nextTomorrow(String time);

  /// No description provided for @pauseTitle.
  ///
  /// In en, this message translates to:
  /// **'Pause reminders'**
  String get pauseTitle;

  /// No description provided for @pauseBody.
  ///
  /// In en, this message translates to:
  /// **'For a meeting, a film or a nap.'**
  String get pauseBody;

  /// No description provided for @pauseHours.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{1 hour} other{{hours} hours}}'**
  String pauseHours(int hours);

  /// No description provided for @pauseTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Until tomorrow'**
  String get pauseTomorrow;

  /// No description provided for @breaksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 break} other{{count} breaks}}'**
  String breaksCount(int count);

  /// No description provided for @noMoreToday.
  ///
  /// In en, this message translates to:
  /// **'No more today'**
  String get noMoreToday;

  /// No description provided for @nextAt.
  ///
  /// In en, this message translates to:
  /// **'Next at {time}'**
  String nextAt(String time);

  /// No description provided for @todayLower.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get todayLower;

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String hoursShort(int hours);

  /// No description provided for @fastOf.
  ///
  /// In en, this message translates to:
  /// **'goal {hours} hours'**
  String fastOf(int hours);

  /// No description provided for @featuresBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on what suits you and leave the rest off. What you turn on shows up under Today.'**
  String get featuresBody;

  /// No description provided for @featuresBreaks.
  ///
  /// In en, this message translates to:
  /// **'Breaks'**
  String get featuresBreaks;

  /// No description provided for @featuresTrack.
  ///
  /// In en, this message translates to:
  /// **'Tracking'**
  String get featuresTrack;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @lastDays.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get lastDays;

  /// No description provided for @startNow.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get startNow;

  /// No description provided for @pauseLabel.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseLabel;

  /// No description provided for @sectionReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get sectionReminders;

  /// No description provided for @remindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get remindMe;

  /// No description provided for @perDay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 reminder a day} other{{count} reminders a day}}'**
  String perDay(int count);

  /// No description provided for @timesADay.
  ///
  /// In en, this message translates to:
  /// **'{count} a day'**
  String timesADay(int count);

  /// No description provided for @howOften.
  ///
  /// In en, this message translates to:
  /// **'How often?'**
  String get howOften;

  /// No description provided for @betweenHours.
  ///
  /// In en, this message translates to:
  /// **'Between'**
  String get betweenHours;

  /// No description provided for @fromTime.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromTime;

  /// No description provided for @toTime.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toTime;

  /// No description provided for @breakDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Nice break'**
  String get breakDoneTitle;

  /// No description provided for @breakDoneBody.
  ///
  /// In en, this message translates to:
  /// **'A glass of water goes well with it.'**
  String get breakDoneBody;

  /// No description provided for @moveHero.
  ///
  /// In en, this message translates to:
  /// **'Move for two minutes'**
  String get moveHero;

  /// No description provided for @moveHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Six easy moves. Standing up, at the office, without breaking a sweat.'**
  String get moveHeroBody;

  /// No description provided for @eyesHero.
  ///
  /// In en, this message translates to:
  /// **'Rest your eyes'**
  String get eyesHero;

  /// No description provided for @eyesHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Every 20 minutes, look 6 metres (20 feet) away for 20 seconds.'**
  String get eyesHeroBody;

  /// No description provided for @stepsDenied.
  ///
  /// In en, this message translates to:
  /// **'To count your steps, allow physical activity in the app\'s settings.'**
  String get stepsDenied;

  /// No description provided for @stepsUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This phone has no step counter, or its Google Play services are out of date.'**
  String get stepsUnsupported;

  /// No description provided for @ofSteps.
  ///
  /// In en, this message translates to:
  /// **'of {goal} steps'**
  String ofSteps(String goal);

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @energy.
  ///
  /// In en, this message translates to:
  /// **'Energy burned'**
  String get energy;

  /// No description provided for @hourUnit.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get hourUnit;

  /// No description provided for @activeHours.
  ///
  /// In en, this message translates to:
  /// **'Active hours'**
  String get activeHours;

  /// No description provided for @stepsByHour.
  ///
  /// In en, this message translates to:
  /// **'By hour'**
  String get stepsByHour;

  /// No description provided for @stepsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 step} other{{count} steps}}'**
  String stepsCount(int count);

  /// No description provided for @stepGoal.
  ///
  /// In en, this message translates to:
  /// **'Step goal'**
  String get stepGoal;

  /// No description provided for @stepsStarted.
  ///
  /// In en, this message translates to:
  /// **'Counting has started. Your steps show up here a few minutes later.'**
  String get stepsStarted;

  /// No description provided for @stepsNote.
  ///
  /// In en, this message translates to:
  /// **'Your phone counts the steps, no account needed. Distance and energy are estimates.'**
  String get stepsNote;

  /// No description provided for @startLabel.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startLabel;

  /// No description provided for @durationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationLabel;

  /// No description provided for @breathNote.
  ///
  /// In en, this message translates to:
  /// **'If you feel dizzy, stop and breathe normally.'**
  String get breathNote;

  /// No description provided for @wellDone.
  ///
  /// In en, this message translates to:
  /// **'Well done'**
  String get wellDone;

  /// No description provided for @getReady.
  ///
  /// In en, this message translates to:
  /// **'Get ready'**
  String get getReady;

  /// No description provided for @breatheIn.
  ///
  /// In en, this message translates to:
  /// **'Breathe in'**
  String get breatheIn;

  /// No description provided for @breatheOut.
  ///
  /// In en, this message translates to:
  /// **'Breathe out'**
  String get breatheOut;

  /// No description provided for @breatheHold.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get breatheHold;

  /// No description provided for @weightNone.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get weightNone;

  /// No description provided for @weightNoneBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first weight and follow the trend here.'**
  String get weightNoneBody;

  /// No description provided for @weightMore.
  ///
  /// In en, this message translates to:
  /// **'Trend chart, 30-day change and target weight'**
  String get weightMore;

  /// No description provided for @weightToday.
  ///
  /// In en, this message translates to:
  /// **'Your weight today'**
  String get weightToday;

  /// No description provided for @weightAdd.
  ///
  /// In en, this message translates to:
  /// **'Add weight'**
  String get weightAdd;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get last7Days;

  /// No description provided for @last30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get last30Days;

  /// No description provided for @toTarget.
  ///
  /// In en, this message translates to:
  /// **'To target'**
  String get toTarget;

  /// No description provided for @weightTarget.
  ///
  /// In en, this message translates to:
  /// **'Target weight'**
  String get weightTarget;

  /// No description provided for @goalFits.
  ///
  /// In en, this message translates to:
  /// **'Your water goal fits your weight'**
  String get goalFits;

  /// No description provided for @goalOff.
  ///
  /// In en, this message translates to:
  /// **'Your water goal could use an update'**
  String get goalOff;

  /// No description provided for @goalRange.
  ///
  /// In en, this message translates to:
  /// **'For this weight, {low} to {high} is a good range.'**
  String goalRange(String low, String high);

  /// No description provided for @vitaminAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a vitamin'**
  String get vitaminAdd;

  /// No description provided for @vitaminsNone.
  ///
  /// In en, this message translates to:
  /// **'None added yet'**
  String get vitaminsNone;

  /// No description provided for @vitaminsDone.
  ///
  /// In en, this message translates to:
  /// **'All taken'**
  String get vitaminsDone;

  /// No description provided for @vitaminsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your list is empty'**
  String get vitaminsEmpty;

  /// No description provided for @vitaminsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add the vitamins or supplements you take and get a reminder on time.'**
  String get vitaminsEmptyBody;

  /// No description provided for @vitaminHint.
  ///
  /// In en, this message translates to:
  /// **'For example vitamin D'**
  String get vitaminHint;

  /// No description provided for @remindAt.
  ///
  /// In en, this message translates to:
  /// **'Remind me at'**
  String get remindAt;

  /// No description provided for @takenCount.
  ///
  /// In en, this message translates to:
  /// **'{count} taken'**
  String takenCount(int count);

  /// No description provided for @vitaminsNote.
  ///
  /// In en, this message translates to:
  /// **'This only reminds you. Ask your doctor what to take.'**
  String get vitaminsNote;

  /// No description provided for @vitaminsMore.
  ///
  /// In en, this message translates to:
  /// **'The free version keeps track of one vitamin.'**
  String get vitaminsMore;

  /// No description provided for @fastStart.
  ///
  /// In en, this message translates to:
  /// **'Start fast'**
  String get fastStart;

  /// No description provided for @fastEnd.
  ///
  /// In en, this message translates to:
  /// **'End fast'**
  String get fastEnd;

  /// No description provided for @fastReady.
  ///
  /// In en, this message translates to:
  /// **'Start when you\'re ready'**
  String get fastReady;

  /// No description provided for @fastReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get fastReached;

  /// No description provided for @fastLeft.
  ///
  /// In en, this message translates to:
  /// **'{duration} to go'**
  String fastLeft(String duration);

  /// No description provided for @fastStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get fastStarted;

  /// No description provided for @fastGoalAt.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get fastGoalAt;

  /// No description provided for @fastHistory.
  ///
  /// In en, this message translates to:
  /// **'Past fasts'**
  String get fastHistory;

  /// No description provided for @fastNote.
  ///
  /// In en, this message translates to:
  /// **'Intermittent fasting is not for you if you are under 18, pregnant or breastfeeding, or have had an eating disorder. If you have diabetes or take medication, talk to your doctor first. Stop if you feel unwell.'**
  String get fastNote;

  /// No description provided for @fastMore.
  ///
  /// In en, this message translates to:
  /// **'The free version has the 12-hour fast and your last two entries.'**
  String get fastMore;

  /// No description provided for @unlockPlus.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Plus'**
  String get unlockPlus;

  /// No description provided for @aiOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. This summary was made on your phone.'**
  String get aiOffline;

  /// No description provided for @aiDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used today\'s AI requests. This summary was made on your phone.'**
  String get aiDailyLimit;

  /// No description provided for @aiDeclined.
  ///
  /// In en, this message translates to:
  /// **'The AI didn\'t answer this request. This summary was made on your phone.'**
  String get aiDeclined;

  /// No description provided for @aiTrialOver.
  ///
  /// In en, this message translates to:
  /// **'This month\'s free use is gone. This summary was made on your phone.'**
  String get aiTrialOver;

  /// No description provided for @aiFreeMonthly.
  ///
  /// In en, this message translates to:
  /// **'Free once a month'**
  String get aiFreeMonthly;

  /// No description provided for @aiFreeAgain.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used this month\'s free one. Next: {date}'**
  String aiFreeAgain(String date);

  /// No description provided for @aiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The AI can\'t be reached right now. This summary was made on your phone.'**
  String get aiUnavailable;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Know what is sent'**
  String get consentTitle;

  /// No description provided for @consentBody.
  ///
  /// In en, this message translates to:
  /// **'For an analysis, a summary of your water log, the activities in your weekly plan, the photo you choose and any wishes you type go to our server and from there to our AI provider, Anthropic. Your daily step count is added if the step counter is on. Your name is never sent. AI can make mistakes.'**
  String get consentBody;

  /// No description provided for @consentAccept.
  ///
  /// In en, this message translates to:
  /// **'Agree and continue'**
  String get consentAccept;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @lastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get lastWeek;

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlier;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Worth noticing'**
  String get insightsTitle;

  /// No description provided for @toolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get toolsTitle;

  /// No description provided for @aiWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Your week, analysed'**
  String get aiWeekTitle;

  /// No description provided for @aiMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Your month, analysed'**
  String get aiMonthTitle;

  /// No description provided for @aiBody.
  ///
  /// In en, this message translates to:
  /// **'Looks at {count, plural, =1{1 entry} other{{count} entries}}, finds your patterns and suggests changes you can apply with one tap.'**
  String aiBody(int count);

  /// No description provided for @aiTooEarly.
  ///
  /// In en, this message translates to:
  /// **'An analysis needs at least {days} full days of entries.'**
  String aiTooEarly(int days);

  /// No description provided for @analyseWeek.
  ///
  /// In en, this message translates to:
  /// **'Analyse the week'**
  String get analyseWeek;

  /// No description provided for @analyseMonth.
  ///
  /// In en, this message translates to:
  /// **'Analyse the month'**
  String get analyseMonth;

  /// No description provided for @byPhone.
  ///
  /// In en, this message translates to:
  /// **'Made on your phone'**
  String get byPhone;

  /// No description provided for @readAll.
  ///
  /// In en, this message translates to:
  /// **'Read all'**
  String get readAll;

  /// No description provided for @working1.
  ///
  /// In en, this message translates to:
  /// **'Reading your entries'**
  String get working1;

  /// No description provided for @working2.
  ///
  /// In en, this message translates to:
  /// **'Looking for patterns'**
  String get working2;

  /// No description provided for @working3.
  ///
  /// In en, this message translates to:
  /// **'Preparing suggestions'**
  String get working3;

  /// No description provided for @daysTitle.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get daysTitle;

  /// No description provided for @calendarBody.
  ///
  /// In en, this message translates to:
  /// **'The fuller the box, the closer to your goal. Tap a day for details.'**
  String get calendarBody;

  /// No description provided for @goalDaysOf.
  ///
  /// In en, this message translates to:
  /// **'Goal reached on {reached} of {days} days'**
  String goalDaysOf(int reached, int days);

  /// No description provided for @tapADay.
  ///
  /// In en, this message translates to:
  /// **'Tap a day for details'**
  String get tapADay;

  /// No description provided for @statAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily average'**
  String get statAverage;

  /// No description provided for @versusBefore.
  ///
  /// In en, this message translates to:
  /// **'{percent} vs. before'**
  String versusBefore(String percent);

  /// No description provided for @statGoalDays.
  ///
  /// In en, this message translates to:
  /// **'Days on goal'**
  String get statGoalDays;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysCount(int count);

  /// No description provided for @statStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak. Best is {best}'**
  String statStreak(int best);

  /// No description provided for @statTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get statTotal;

  /// No description provided for @scoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Hydration score'**
  String get scoreTitle;

  /// No description provided for @scoreBody.
  ///
  /// In en, this message translates to:
  /// **'Out of 100, from three things.'**
  String get scoreBody;

  /// No description provided for @scoreGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get scoreGoal;

  /// No description provided for @scoreGoalBody.
  ///
  /// In en, this message translates to:
  /// **'How much of your daily goal you drink'**
  String get scoreGoalBody;

  /// No description provided for @scoreRegular.
  ///
  /// In en, this message translates to:
  /// **'Spread'**
  String get scoreRegular;

  /// No description provided for @scoreRegularBody.
  ///
  /// In en, this message translates to:
  /// **'The longest gap between glasses'**
  String get scoreRegularBody;

  /// No description provided for @scoreSteady.
  ///
  /// In en, this message translates to:
  /// **'Consistency'**
  String get scoreSteady;

  /// No description provided for @scoreSteadyBody.
  ///
  /// In en, this message translates to:
  /// **'How alike your days are'**
  String get scoreSteadyBody;

  /// No description provided for @scoreUnit.
  ///
  /// In en, this message translates to:
  /// **'points'**
  String get scoreUnit;

  /// No description provided for @hoursTitle.
  ///
  /// In en, this message translates to:
  /// **'When you drink'**
  String get hoursTitle;

  /// No description provided for @hoursPeak.
  ///
  /// In en, this message translates to:
  /// **'Mostly between {from} and {to}'**
  String hoursPeak(String from, String to);

  /// No description provided for @addToDay.
  ///
  /// In en, this message translates to:
  /// **'Add to this day'**
  String get addToDay;

  /// No description provided for @noEntriesDay.
  ///
  /// In en, this message translates to:
  /// **'No entries on this day.'**
  String get noEntriesDay;

  /// No description provided for @weekReport.
  ///
  /// In en, this message translates to:
  /// **'Weekly analysis'**
  String get weekReport;

  /// No description provided for @monthReport.
  ///
  /// In en, this message translates to:
  /// **'Monthly analysis'**
  String get monthReport;

  /// No description provided for @analyseAgain.
  ///
  /// In en, this message translates to:
  /// **'Analyse again'**
  String get analyseAgain;

  /// No description provided for @findingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Findings'**
  String get findingsTitle;

  /// No description provided for @nextTitle.
  ///
  /// In en, this message translates to:
  /// **'What to do next'**
  String get nextTitle;

  /// No description provided for @writtenAt.
  ///
  /// In en, this message translates to:
  /// **'Written {time}'**
  String writtenAt(String time);

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'General information, not medical advice.'**
  String get disclaimer;

  /// No description provided for @flagText.
  ///
  /// In en, this message translates to:
  /// **'Wrong or inappropriate? Report it'**
  String get flagText;

  /// No description provided for @flagDone.
  ///
  /// In en, this message translates to:
  /// **'Thank you, we\'ll look into it.'**
  String get flagDone;

  /// No description provided for @flagFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send it. Please try again later.'**
  String get flagFailed;

  /// No description provided for @adviceGoal.
  ///
  /// In en, this message translates to:
  /// **'Set goal to {amount}'**
  String adviceGoal(String amount);

  /// No description provided for @adviceInterval.
  ///
  /// In en, this message translates to:
  /// **'Remind me every {minutes} minutes'**
  String adviceInterval(int minutes);

  /// No description provided for @adviceQuiet.
  ///
  /// In en, this message translates to:
  /// **'Go quiet {minutes} min before bed'**
  String adviceQuiet(int minutes);

  /// No description provided for @advicePlan.
  ///
  /// In en, this message translates to:
  /// **'Make a water plan'**
  String get advicePlan;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @applied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get applied;

  /// No description provided for @planTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal water plan'**
  String get planTitle;

  /// No description provided for @planBody.
  ///
  /// In en, this message translates to:
  /// **'A plan for your day, hour by hour'**
  String get planBody;

  /// No description provided for @planActive.
  ///
  /// In en, this message translates to:
  /// **'Your plan is active'**
  String get planActive;

  /// No description provided for @planUse.
  ///
  /// In en, this message translates to:
  /// **'Use this plan'**
  String get planUse;

  /// No description provided for @planUsed.
  ///
  /// In en, this message translates to:
  /// **'Your reminders now follow the plan'**
  String get planUsed;

  /// No description provided for @planSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 glass} other{{count} glasses}}, {amount} in total'**
  String planSummary(int count, String amount);

  /// No description provided for @planChange.
  ///
  /// In en, this message translates to:
  /// **'Change my wishes'**
  String get planChange;

  /// No description provided for @planWorking.
  ///
  /// In en, this message translates to:
  /// **'Preparing your plan'**
  String get planWorking;

  /// No description provided for @planHeadline.
  ///
  /// In en, this message translates to:
  /// **'What are your days like?'**
  String get planHeadline;

  /// No description provided for @planIntro.
  ///
  /// In en, this message translates to:
  /// **'Based on your log, your bedtime and the wishes below.'**
  String get planIntro;

  /// No description provided for @planHint.
  ///
  /// In en, this message translates to:
  /// **'For example: meetings at noon, workout in the evening'**
  String get planHint;

  /// No description provided for @planCreate.
  ///
  /// In en, this message translates to:
  /// **'Create plan'**
  String get planCreate;

  /// No description provided for @planCreateNew.
  ///
  /// In en, this message translates to:
  /// **'Create a new plan'**
  String get planCreateNew;

  /// No description provided for @planCurrent.
  ///
  /// In en, this message translates to:
  /// **'Your current plan'**
  String get planCurrent;

  /// No description provided for @planDrop.
  ///
  /// In en, this message translates to:
  /// **'Stop using the plan'**
  String get planDrop;

  /// No description provided for @wishDesk.
  ///
  /// In en, this message translates to:
  /// **'I sit at a desk'**
  String get wishDesk;

  /// No description provided for @wishNight.
  ///
  /// In en, this message translates to:
  /// **'No waking up at night'**
  String get wishNight;

  /// No description provided for @wishNoon.
  ///
  /// In en, this message translates to:
  /// **'I forget around noon'**
  String get wishNoon;

  /// No description provided for @wishShift.
  ///
  /// In en, this message translates to:
  /// **'I work shifts'**
  String get wishShift;

  /// No description provided for @measureTitle.
  ///
  /// In en, this message translates to:
  /// **'Measure your glass'**
  String get measureTitle;

  /// No description provided for @measureBody.
  ///
  /// In en, this message translates to:
  /// **'Take a photo and find out how much it holds'**
  String get measureBody;

  /// No description provided for @measureHow.
  ///
  /// In en, this message translates to:
  /// **'Photograph the empty glass or bottle from the side, with all of it in view.'**
  String get measureHow;

  /// No description provided for @measureWorking.
  ///
  /// In en, this message translates to:
  /// **'Measuring'**
  String get measureWorking;

  /// No description provided for @measureNotFound.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t find a glass or bottle in the photo. Try a closer shot.'**
  String get measureNotFound;

  /// No description provided for @measureUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Measuring isn\'t available right now.'**
  String get measureUnavailable;

  /// No description provided for @measureUnsure.
  ///
  /// In en, this message translates to:
  /// **'A rough estimate. Adjust it if needed.'**
  String get measureUnsure;

  /// No description provided for @photoFailed.
  ///
  /// In en, this message translates to:
  /// **'The photo couldn\'t be opened.'**
  String get photoFailed;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @fromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get fromGallery;

  /// No description provided for @saveAsCup.
  ///
  /// In en, this message translates to:
  /// **'Save as my glass'**
  String get saveAsCup;

  /// No description provided for @cupSaved.
  ///
  /// In en, this message translates to:
  /// **'Your glass is now {amount}'**
  String cupSaved(String amount);

  /// No description provided for @dailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get dailyGoal;

  /// No description provided for @goalCalcTitle.
  ///
  /// In en, this message translates to:
  /// **'Work it out for me'**
  String get goalCalcTitle;

  /// No description provided for @suggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get suggested;

  /// No description provided for @useThis.
  ///
  /// In en, this message translates to:
  /// **'Use this'**
  String get useThis;

  /// No description provided for @goalNote.
  ///
  /// In en, this message translates to:
  /// **'A rule of thumb based on weight and activity. If you are pregnant or have a kidney or heart condition, follow your doctor\'s advice.'**
  String get goalNote;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @activityLevel.
  ///
  /// In en, this message translates to:
  /// **'How active are your days?'**
  String get activityLevel;

  /// No description provided for @activity1.
  ///
  /// In en, this message translates to:
  /// **'Mostly sitting'**
  String get activity1;

  /// No description provided for @activity2.
  ///
  /// In en, this message translates to:
  /// **'Some movement'**
  String get activity2;

  /// No description provided for @activity3.
  ///
  /// In en, this message translates to:
  /// **'On my feet'**
  String get activity3;

  /// No description provided for @activity4.
  ///
  /// In en, this message translates to:
  /// **'Regular workouts'**
  String get activity4;

  /// No description provided for @waterReminders.
  ///
  /// In en, this message translates to:
  /// **'Water reminders'**
  String get waterReminders;

  /// No description provided for @whenTitle.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get whenTitle;

  /// No description provided for @awakeHours.
  ///
  /// In en, this message translates to:
  /// **'Your waking hours'**
  String get awakeHours;

  /// No description provided for @wakeTime.
  ///
  /// In en, this message translates to:
  /// **'Wake up'**
  String get wakeTime;

  /// No description provided for @sleepTime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get sleepTime;

  /// No description provided for @autoLabel.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get autoLabel;

  /// No description provided for @autoBody.
  ///
  /// In en, this message translates to:
  /// **'Based on your goal and glass: every {minutes} minutes right now.'**
  String autoBody(int minutes);

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @quietBeforeBed.
  ///
  /// In en, this message translates to:
  /// **'Quiet before bed'**
  String get quietBeforeBed;

  /// No description provided for @quietBody.
  ///
  /// In en, this message translates to:
  /// **'Moves your glasses earlier in the day, so you sleep through.'**
  String get quietBody;

  /// No description provided for @onTime.
  ///
  /// In en, this message translates to:
  /// **'Right on time'**
  String get onTime;

  /// No description provided for @onTimeBody.
  ///
  /// In en, this message translates to:
  /// **'To save battery, Android may hold a reminder back for over half an hour. Turn this on to get it on the minute.'**
  String get onTimeBody;

  /// No description provided for @toneTitle.
  ///
  /// In en, this message translates to:
  /// **'Tone'**
  String get toneTitle;

  /// No description provided for @toneFunny.
  ///
  /// In en, this message translates to:
  /// **'Funny'**
  String get toneFunny;

  /// No description provided for @tonePlain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get tonePlain;

  /// No description provided for @toneCoach.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get toneCoach;

  /// No description provided for @smartTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart behaviour'**
  String get smartTitle;

  /// No description provided for @stopAtGoal.
  ///
  /// In en, this message translates to:
  /// **'Stop once the goal is reached'**
  String get stopAtGoal;

  /// No description provided for @skipAfterDrink.
  ///
  /// In en, this message translates to:
  /// **'Skip if I just drank'**
  String get skipAfterDrink;

  /// No description provided for @saveStreak.
  ///
  /// In en, this message translates to:
  /// **'Warn me in the evening if my streak is at risk'**
  String get saveStreak;

  /// No description provided for @analysisReminder.
  ///
  /// In en, this message translates to:
  /// **'Tell me when an analysis is ready'**
  String get analysisReminder;

  /// No description provided for @analysisReminderBody.
  ///
  /// In en, this message translates to:
  /// **'On Mondays and on the first of the month'**
  String get analysisReminderBody;

  /// No description provided for @notifChannelName.
  ///
  /// In en, this message translates to:
  /// **'Water reminders'**
  String get notifChannelName;

  /// No description provided for @notifChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Reminders to drink water during the day.'**
  String get notifChannelDesc;

  /// No description provided for @notifExtrasName.
  ///
  /// In en, this message translates to:
  /// **'Breaks and tracking'**
  String get notifExtrasName;

  /// No description provided for @notifExtrasDesc.
  ///
  /// In en, this message translates to:
  /// **'Reminders for movement, eyes, vitamins and fasting.'**
  String get notifExtrasDesc;

  /// No description provided for @notifAnalysisName.
  ///
  /// In en, this message translates to:
  /// **'Analyses'**
  String get notifAnalysisName;

  /// No description provided for @notifAnalysisDesc.
  ///
  /// In en, this message translates to:
  /// **'When a weekly or monthly analysis is ready.'**
  String get notifAnalysisDesc;

  /// No description provided for @notifTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for water'**
  String get notifTitle;

  /// No description provided for @notifPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Next glass: {amount}'**
  String notifPlanTitle(String amount);

  /// No description provided for @notifMorningTitle.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get notifMorningTitle;

  /// No description provided for @notifMorningBody.
  ///
  /// In en, this message translates to:
  /// **'Start the day with a glass of water.'**
  String get notifMorningBody;

  /// No description provided for @notifStreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Your {count}-day streak could end today'**
  String notifStreakTitle(int count);

  /// No description provided for @notifStreakBody.
  ///
  /// In en, this message translates to:
  /// **'There\'s still time to reach your goal.'**
  String get notifStreakBody;

  /// No description provided for @notifBeforeTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming up: {activity}'**
  String notifBeforeTitle(String activity);

  /// No description provided for @notifBeforeBody.
  ///
  /// In en, this message translates to:
  /// **'A glass of water before you start will do you good.'**
  String get notifBeforeBody;

  /// No description provided for @notifAfterTitle.
  ///
  /// In en, this message translates to:
  /// **'{activity} done?'**
  String notifAfterTitle(String activity);

  /// No description provided for @notifAfterBody.
  ///
  /// In en, this message translates to:
  /// **'Put back what you lost. Today\'s goal has {amount} extra for it.'**
  String notifAfterBody(String amount);

  /// No description provided for @notifActionDrink.
  ///
  /// In en, this message translates to:
  /// **'I drank {amount}'**
  String notifActionDrink(String amount);

  /// No description provided for @notifActionSnooze.
  ///
  /// In en, this message translates to:
  /// **'In 15 min'**
  String get notifActionSnooze;

  /// No description provided for @notifActionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get notifActionDone;

  /// No description provided for @notifActionTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get notifActionTaken;

  /// No description provided for @notifVitaminBody.
  ///
  /// In en, this message translates to:
  /// **'It\'s time to take it.'**
  String get notifVitaminBody;

  /// No description provided for @notifFastTitle.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours done'**
  String notifFastTitle(int hours);

  /// No description provided for @notifFastBody.
  ///
  /// In en, this message translates to:
  /// **'You reached your fasting goal. A glass of water is a good first step.'**
  String get notifFastBody;

  /// No description provided for @notifWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Your weekly analysis is ready'**
  String get notifWeekTitle;

  /// No description provided for @notifWeekBody.
  ///
  /// In en, this message translates to:
  /// **'See how last week went.'**
  String get notifWeekBody;

  /// No description provided for @notifMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Your monthly analysis is ready'**
  String get notifMonthTitle;

  /// No description provided for @notifMonthBody.
  ///
  /// In en, this message translates to:
  /// **'See how last month went.'**
  String get notifMonthBody;

  /// No description provided for @plusName.
  ///
  /// In en, this message translates to:
  /// **'Bob Plus'**
  String get plusName;

  /// No description provided for @plusTeaser.
  ///
  /// In en, this message translates to:
  /// **'Every analysis, every feature, no ads'**
  String get plusTeaser;

  /// No description provided for @plusActive.
  ///
  /// In en, this message translates to:
  /// **'You\'re a Plus member'**
  String get plusActive;

  /// No description provided for @plusActiveBody.
  ///
  /// In en, this message translates to:
  /// **'Everything is unlocked. Thank you for your support.'**
  String get plusActiveBody;

  /// No description provided for @plusWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome aboard'**
  String get plusWelcome;

  /// No description provided for @plusHeadline.
  ///
  /// In en, this message translates to:
  /// **'Let your data guide you'**
  String get plusHeadline;

  /// No description provided for @plusHeadlineNoAi.
  ///
  /// In en, this message translates to:
  /// **'Take care of your whole day'**
  String get plusHeadlineNoAi;

  /// No description provided for @plusAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Weekly and monthly analysis'**
  String get plusAnalysis;

  /// No description provided for @plusAnalysisBody.
  ///
  /// In en, this message translates to:
  /// **'AI finds your patterns and suggests changes you apply with one tap.'**
  String get plusAnalysisBody;

  /// No description provided for @plusPlan.
  ///
  /// In en, this message translates to:
  /// **'Personal water plan'**
  String get plusPlan;

  /// No description provided for @plusPlanBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders hour by hour, built around work and sleep.'**
  String get plusPlanBody;

  /// No description provided for @plusWeekHeatBody.
  ///
  /// In en, this message translates to:
  /// **'Weekly plan, weather and steps: your goal is worked out for each day.'**
  String get plusWeekHeatBody;

  /// No description provided for @plusMeasure.
  ///
  /// In en, this message translates to:
  /// **'Measure by photo'**
  String get plusMeasure;

  /// No description provided for @plusModules.
  ///
  /// In en, this message translates to:
  /// **'Breathing, weight, vitamins, intermittent fasting'**
  String get plusModules;

  /// No description provided for @plusModulesBody.
  ///
  /// In en, this message translates to:
  /// **'Every breathing rhythm, the weight chart, any number of vitamins and intermittent fasts of up to 18 hours.'**
  String get plusModulesBody;

  /// No description provided for @compareFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get compareFree;

  /// No description provided for @compareAMonth.
  ///
  /// In en, this message translates to:
  /// **'{count} a month'**
  String compareAMonth(int count);

  /// No description provided for @compareActivities.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity} other{{count} activities}}'**
  String compareActivities(int count);

  /// No description provided for @compareModules.
  ///
  /// In en, this message translates to:
  /// **'Breathing, weight, vitamins, intermittent fasting'**
  String get compareModules;

  /// No description provided for @compareBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get compareBasic;

  /// No description provided for @compareAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get compareAll;

  /// No description provided for @compareHeat.
  ///
  /// In en, this message translates to:
  /// **'Goal follows the weather'**
  String get compareHeat;

  /// No description provided for @compareNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get compareNo;

  /// No description provided for @compareYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get compareYes;

  /// No description provided for @plusNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get plusNoAds;

  /// No description provided for @plusManage.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get plusManage;

  /// No description provided for @planMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planMonthly;

  /// No description provided for @pricePerMonth.
  ///
  /// In en, this message translates to:
  /// **'{price}/month'**
  String pricePerMonth(String price);

  /// No description provided for @startTrial.
  ///
  /// In en, this message translates to:
  /// **'Try {days} days free'**
  String startTrial(int days);

  /// No description provided for @trialFirst.
  ///
  /// In en, this message translates to:
  /// **'First {days} days'**
  String trialFirst(int days);

  /// No description provided for @trialThen.
  ///
  /// In en, this message translates to:
  /// **'After that'**
  String get trialThen;

  /// No description provided for @subscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscribe;

  /// No description provided for @termsTrial.
  ///
  /// In en, this message translates to:
  /// **'{days} days free, then {price}. Renews automatically until you cancel. Cancel any time in Google Play; cancel before the trial ends and you pay nothing.'**
  String termsTrial(int days, String price);

  /// No description provided for @termsPaid.
  ///
  /// In en, this message translates to:
  /// **'{price}. Renews automatically until you cancel. Cancel any time in Google Play.'**
  String termsPaid(String price);

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get restore;

  /// No description provided for @restoreNone.
  ///
  /// In en, this message translates to:
  /// **'No active subscription found on this Google account.'**
  String get restoreNone;

  /// No description provided for @purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase wasn\'t completed. You haven\'t been charged.'**
  String get purchaseFailed;

  /// No description provided for @storeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Bob Plus can\'t be bought right now. Check your connection and Google Play, then try again.'**
  String get storeUnavailable;

  /// No description provided for @storeRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get storeRetry;

  /// No description provided for @purchasePending.
  ///
  /// In en, this message translates to:
  /// **'Your payment is being processed. Bob Plus turns on by itself as soon as it goes through.'**
  String get purchasePending;

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get languageSystem;

  /// No description provided for @sectionMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get sectionMore;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @unitTitle.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitTitle;

  /// No description provided for @tiltWater.
  ///
  /// In en, this message translates to:
  /// **'Water follows the tilt of the phone'**
  String get tiltWater;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @cupSize.
  ///
  /// In en, this message translates to:
  /// **'Your glass'**
  String get cupSize;

  /// No description provided for @cupBody.
  ///
  /// In en, this message translates to:
  /// **'The amount one tap adds.'**
  String get cupBody;

  /// No description provided for @addWidget.
  ///
  /// In en, this message translates to:
  /// **'Add a home screen widget'**
  String get addWidget;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export your log (CSV)'**
  String get exportData;

  /// No description provided for @privacyOptions.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy options'**
  String get privacyOptions;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @permissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s turn on reminders'**
  String get permissionTitle;

  /// No description provided for @permBullet1.
  ///
  /// In en, this message translates to:
  /// **'Only during your waking hours'**
  String get permBullet1;

  /// No description provided for @permBullet2.
  ///
  /// In en, this message translates to:
  /// **'Quiet once you reach your goal'**
  String get permBullet2;

  /// No description provided for @permBullet3.
  ///
  /// In en, this message translates to:
  /// **'Log a glass right from the notification'**
  String get permBullet3;

  /// No description provided for @permissionAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow reminders'**
  String get permissionAllow;

  /// No description provided for @onbWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'This is Bob.'**
  String get onbWelcomeTitle;

  /// No description provided for @onbWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'His tank fills up as you drink. Let\'s have it full by tonight.'**
  String get onbWelcomeBody;

  /// No description provided for @onbStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onbStart;

  /// No description provided for @onbNameTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get onbNameTitle;

  /// No description provided for @onbNameBody.
  ///
  /// In en, this message translates to:
  /// **'It stays on your phone. Leave it empty if you like.'**
  String get onbNameBody;

  /// No description provided for @onbBodyTitle.
  ///
  /// In en, this message translates to:
  /// **'How much water do you need?'**
  String get onbBodyTitle;

  /// No description provided for @onbBodyBody.
  ///
  /// In en, this message translates to:
  /// **'Your daily goal depends on your weight and activity.'**
  String get onbBodyBody;

  /// No description provided for @onbDayTitle.
  ///
  /// In en, this message translates to:
  /// **'What does your day look like?'**
  String get onbDayTitle;

  /// No description provided for @onbDayBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders only come between these hours.'**
  String get onbDayBody;

  /// No description provided for @onbExtras.
  ///
  /// In en, this message translates to:
  /// **'Want these too?'**
  String get onbExtras;

  /// No description provided for @onbPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Your daily goal'**
  String get onbPlanTitle;

  /// No description provided for @onbPlanTitleName.
  ///
  /// In en, this message translates to:
  /// **'{name}, your daily goal'**
  String onbPlanTitleName(String name);

  /// No description provided for @onbPlanBody.
  ///
  /// In en, this message translates to:
  /// **'That\'s about {count} glasses a day. Expect a reminder every {minutes} minutes while you\'re awake.'**
  String onbPlanBody(int count, int minutes);

  /// No description provided for @onbFinish.
  ///
  /// In en, this message translates to:
  /// **'Meet Bob'**
  String get onbFinish;

  /// No description provided for @newsTitle.
  ///
  /// In en, this message translates to:
  /// **'A fresh start'**
  String get newsTitle;

  /// No description provided for @news1.
  ///
  /// In en, this message translates to:
  /// **'Bob is an octopus now. His tank fills up as you drink, to the brim at your goal.'**
  String get news1;

  /// No description provided for @news2.
  ///
  /// In en, this message translates to:
  /// **'Weekly and monthly analyses, and a water plan made for you.'**
  String get news2;

  /// No description provided for @news3.
  ///
  /// In en, this message translates to:
  /// **'With Plus, your goal follows your weekly plan, the weather and your steps.'**
  String get news3;

  /// No description provided for @news4.
  ///
  /// In en, this message translates to:
  /// **'Step counter, movement breaks and eye breaks. Turn them on under Features.'**
  String get news4;

  /// No description provided for @newsButton.
  ///
  /// In en, this message translates to:
  /// **'Take a look'**
  String get newsButton;

  /// No description provided for @adaptiveTitle.
  ///
  /// In en, this message translates to:
  /// **'A goal that follows your day'**
  String get adaptiveTitle;

  /// No description provided for @adaptiveBody.
  ///
  /// In en, this message translates to:
  /// **'Gym days, hot weather, lots of steps: your goal goes up by itself.'**
  String get adaptiveBody;

  /// No description provided for @adaptiveButton.
  ///
  /// In en, this message translates to:
  /// **'See what Plus adds'**
  String get adaptiveButton;

  /// No description provided for @adaptiveWeather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get adaptiveWeather;

  /// No description provided for @adaptiveSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get adaptiveSteps;

  /// No description provided for @plusWeekBody.
  ///
  /// In en, this message translates to:
  /// **'Put gym, walks and work on their days. The goal goes up on those days, with a reminder before and after.'**
  String get plusWeekBody;

  /// No description provided for @plusHeatBody.
  ///
  /// In en, this message translates to:
  /// **'Pick your city. When it gets hot, your goal goes up with it.'**
  String get plusHeatBody;

  /// No description provided for @plusStepsBody.
  ///
  /// In en, this message translates to:
  /// **'The more you walk, the more water you need. The goal keeps up with your steps.'**
  String get plusStepsBody;

  /// No description provided for @compareSteps.
  ///
  /// In en, this message translates to:
  /// **'Goal follows your steps'**
  String get compareSteps;

  /// No description provided for @nudgeWidgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Your water on the home screen'**
  String get nudgeWidgetTitle;

  /// No description provided for @nudgeWidgetBody.
  ///
  /// In en, this message translates to:
  /// **'See where you are without opening the app, and add a glass with one tap.'**
  String get nudgeWidgetBody;

  /// No description provided for @nudgeWidgetButton.
  ///
  /// In en, this message translates to:
  /// **'Add to home screen'**
  String get nudgeWidgetButton;

  /// No description provided for @nudgePlusButton.
  ///
  /// In en, this message translates to:
  /// **'Discover Plus'**
  String get nudgePlusButton;

  /// No description provided for @planCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Make a water plan for your week'**
  String get planCardTitle;

  /// No description provided for @planCardBody.
  ///
  /// In en, this message translates to:
  /// **'Pick your active days. The water goal goes up on those days by itself.'**
  String get planCardBody;

  /// No description provided for @planCardButton.
  ///
  /// In en, this message translates to:
  /// **'Let\'s make my plan'**
  String get planCardButton;

  /// No description provided for @planCardReady.
  ///
  /// In en, this message translates to:
  /// **'Your plan is waiting'**
  String get planCardReady;

  /// No description provided for @planCardOpen.
  ///
  /// In en, this message translates to:
  /// **'Open my plan'**
  String get planCardOpen;

  /// No description provided for @planTryTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap an activity'**
  String get planTryTitle;

  /// No description provided for @planTryBody.
  ///
  /// In en, this message translates to:
  /// **'See right away how your week changes.'**
  String get planTryBody;

  /// No description provided for @planQuick.
  ///
  /// In en, this message translates to:
  /// **'What\'s in your week?'**
  String get planQuick;

  /// No description provided for @planQuickBody.
  ///
  /// In en, this message translates to:
  /// **'You can change the days and the length later.'**
  String get planQuickBody;

  /// No description provided for @planPreview.
  ///
  /// In en, this message translates to:
  /// **'You\'re trying it out. Your goal follows the plan with Plus.'**
  String get planPreview;

  /// No description provided for @exampleTitle.
  ///
  /// In en, this message translates to:
  /// **'Try out a day'**
  String get exampleTitle;

  /// No description provided for @exampleBody.
  ///
  /// In en, this message translates to:
  /// **'Your steps and the weather count too. Move the sliders.'**
  String get exampleBody;

  /// No description provided for @exampleSteps.
  ///
  /// In en, this message translates to:
  /// **'{steps} steps'**
  String exampleSteps(String steps);

  /// No description provided for @exampleTotal.
  ///
  /// In en, this message translates to:
  /// **'That day\'s goal'**
  String get exampleTotal;

  /// No description provided for @nudgePlusTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}, this is for you'**
  String nudgePlusTitle(String name);

  /// No description provided for @nudgePlusTitleNoName.
  ///
  /// In en, this message translates to:
  /// **'This is for you'**
  String get nudgePlusTitleNoName;

  /// No description provided for @nudgePlusStreak.
  ///
  /// In en, this message translates to:
  /// **'You have reached your goal {count} days in a row. Plus suits you.'**
  String nudgePlusStreak(int count);

  /// No description provided for @nudgePlusBody.
  ///
  /// In en, this message translates to:
  /// **'You drink the water, Plus takes care of the rest.'**
  String get nudgePlusBody;

  /// No description provided for @passYou.
  ///
  /// In en, this message translates to:
  /// **'Made for you'**
  String get passYou;

  /// No description provided for @perkWeek.
  ///
  /// In en, this message translates to:
  /// **'A goal that fits your week'**
  String get perkWeek;

  /// No description provided for @perkWeather.
  ///
  /// In en, this message translates to:
  /// **'Adjusts to the weather'**
  String get perkWeather;

  /// No description provided for @perkAll.
  ///
  /// In en, this message translates to:
  /// **'Every feature'**
  String get perkAll;

  /// No description provided for @fastIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Water is fine, food waits'**
  String get fastIntroTitle;

  /// No description provided for @fastIntroBody.
  ///
  /// In en, this message translates to:
  /// **'For some hours of the day you don\'t eat, for the rest you eat as usual. You never stop drinking water.'**
  String get fastIntroBody;

  /// No description provided for @fastPlan.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours without food, {rest} hours to eat'**
  String fastPlan(int hours, int rest);

  /// No description provided for @fastLevel12.
  ///
  /// In en, this message translates to:
  /// **'Good to start with. You sleep through most of it.'**
  String get fastLevel12;

  /// No description provided for @fastLevel14.
  ///
  /// In en, this message translates to:
  /// **'The next step once 12 hours feel easy.'**
  String get fastLevel14;

  /// No description provided for @fastLevel16.
  ///
  /// In en, this message translates to:
  /// **'The best known pattern. Most people skip breakfast.'**
  String get fastLevel16;

  /// No description provided for @fastLevel18.
  ///
  /// In en, this message translates to:
  /// **'A long stretch. Get used to the shorter ones first.'**
  String get fastLevel18;

  /// No description provided for @fastBarFast.
  ///
  /// In en, this message translates to:
  /// **'No food, water is fine'**
  String get fastBarFast;

  /// No description provided for @fastBarEat.
  ///
  /// In en, this message translates to:
  /// **'Time to eat'**
  String get fastBarEat;

  /// No description provided for @fastExample.
  ///
  /// In en, this message translates to:
  /// **'Example: last bite at {from}, next meal at {to}.'**
  String fastExample(String from, String to);

  /// No description provided for @fastHoursTitle.
  ///
  /// In en, this message translates to:
  /// **'While you fast'**
  String get fastHoursTitle;

  /// No description provided for @fastYes.
  ///
  /// In en, this message translates to:
  /// **'Fine'**
  String get fastYes;

  /// No description provided for @fastYesList.
  ///
  /// In en, this message translates to:
  /// **'Water\nSparkling water\nPlain tea\nBlack coffee'**
  String get fastYesList;

  /// No description provided for @fastNo.
  ///
  /// In en, this message translates to:
  /// **'Can wait'**
  String get fastNo;

  /// No description provided for @fastNoList.
  ///
  /// In en, this message translates to:
  /// **'Food and snacks\nMilk\nJuice\nSweet drinks'**
  String get fastNoList;

  /// No description provided for @fastNotTitle.
  ///
  /// In en, this message translates to:
  /// **'Often mixed up'**
  String get fastNotTitle;

  /// No description provided for @fastNotRamadan.
  ///
  /// In en, this message translates to:
  /// **'Not a Ramadan fast'**
  String get fastNotRamadan;

  /// No description provided for @fastNotRamadanBody.
  ///
  /// In en, this message translates to:
  /// **'During Ramadan you don\'t drink by day either. Here water is always fine.'**
  String get fastNotRamadanBody;

  /// No description provided for @fastNotWater.
  ///
  /// In en, this message translates to:
  /// **'Not a water fast'**
  String get fastNotWater;

  /// No description provided for @fastNotWaterBody.
  ///
  /// In en, this message translates to:
  /// **'On a water fast people have nothing but water for days. Here you eat every day, only at set hours.'**
  String get fastNotWaterBody;

  /// No description provided for @fastDrink.
  ///
  /// In en, this message translates to:
  /// **'Keep drinking water'**
  String get fastDrink;

  /// No description provided for @notifEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to drink today?'**
  String get notifEmptyTitle;

  /// No description provided for @notifGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal reached!'**
  String get notifGoalTitle;

  /// No description provided for @notifGoalBody.
  ///
  /// In en, this message translates to:
  /// **'Bob\'s tank is full to the brim. See you tomorrow.'**
  String get notifGoalBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
