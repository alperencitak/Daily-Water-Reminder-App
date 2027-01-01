// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Daily Water Reminder';

  @override
  String get navToday => 'Today';

  @override
  String get navAnalysis => 'Analysis';

  @override
  String get navFeatures => 'Features';

  @override
  String get navSettings => 'Settings';

  @override
  String get ok => 'OK';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get undo => 'Undo';

  @override
  String get skip => 'Skip';

  @override
  String get notNow => 'Not now';

  @override
  String get resume => 'Resume';

  @override
  String get continueLabel => 'Continue';

  @override
  String get offLabel => 'Off';

  @override
  String get notSet => 'Not set';

  @override
  String get aiLabel => 'AI';

  @override
  String get greetMorning => 'Good morning';

  @override
  String get greetAfternoon => 'Good afternoon';

  @override
  String get greetEvening => 'Good evening';

  @override
  String get greetNight => 'Good night';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get notificationsBlocked =>
      'Notifications are off. Tap to allow them, so your reminders can reach you.';

  @override
  String tankGoal(String amount) {
    return 'Goal $amount';
  }

  @override
  String tankLeft(String amount) {
    return '$amount to go';
  }

  @override
  String get tankFirst => 'Waiting for the first glass';

  @override
  String tankGlasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'About $count glasses',
      one: 'About one glass',
    );
    return '$_temp0';
  }

  @override
  String get tankFull => 'The tank is full';

  @override
  String get tankFullNote => 'Anything more is up to you';

  @override
  String tankSemantics(
    String total,
    String goal,
    String pace,
    String title,
    String note,
  ) {
    return 'You drank $total today. Goal $goal. $pace. $title. $note.';
  }

  @override
  String get paceDone => 'Goal reached';

  @override
  String paceBehind(String amount) {
    return '$amount behind';
  }

  @override
  String paceAhead(String amount) {
    return '$amount ahead';
  }

  @override
  String get paceOn => 'Right on track';

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(int hours) {
    return '$hours h';
  }

  @override
  String durationBoth(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String added(String amount) {
    return '$amount added';
  }

  @override
  String get entryDeleted => 'Entry deleted';

  @override
  String get slowDownTitle => 'Slow down a little';

  @override
  String get slowDownBody =>
      'That is more than a litre within an hour, faster than your body can handle. Take a break before the next glass.';

  @override
  String get amountTitle => 'How much did you drink?';

  @override
  String get editEntry => 'Edit entry';

  @override
  String get timeLabel => 'Time';

  @override
  String get nowLabel => 'Now';

  @override
  String addAmount(String amount) {
    return 'Add $amount';
  }

  @override
  String get deleteLabel => 'Delete';

  @override
  String get customAmount => 'Other amount';

  @override
  String get otherAmount => 'Enter another amount';

  @override
  String get flowTitle => 'How your day flows';

  @override
  String get flowDrunk => 'You drank';

  @override
  String get flowPace => 'Goal pace';

  @override
  String get logTitle => 'Today\'s log';

  @override
  String get logTitlePlain => 'Entries';

  @override
  String get noEntriesYet => 'Nothing yet. The first glass is the easiest.';

  @override
  String get goalToday => 'Today\'s goal';

  @override
  String get goalHint =>
      'A workout, hot weather or a long day? Raise your goal to match.';

  @override
  String get goalUsual => 'Your usual goal';

  @override
  String goalCapped(String amount) {
    return 'No more than $amount is added to a day.';
  }

  @override
  String get goalAdd => 'Add to today';

  @override
  String goalRaised(String amount) {
    return 'Today\'s goal is now $amount';
  }

  @override
  String get extraPlanned => 'From your weekly plan';

  @override
  String get extraOnce => 'Today only';

  @override
  String get extraSteps => 'Your steps';

  @override
  String get extraHeat => 'Warm weather';

  @override
  String get extraSkipped => 'Not today';

  @override
  String get removeLabel => 'Remove';

  @override
  String get onceTitle => 'What\'s different today?';

  @override
  String get onceBody => 'This raises today\'s goal only.';

  @override
  String onceAdd(String amount) {
    return 'Add $amount to the goal';
  }

  @override
  String get weekPlan => 'Weekly plan';

  @override
  String get weekEmptyTitle => 'A goal that fits your week';

  @override
  String get weekEmptyBody =>
      'Add what you do every week. The goal goes up by itself on those days.';

  @override
  String weekActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active days a week',
      one: '1 active day a week',
    );
    return '$_temp0';
  }

  @override
  String weekExtra(String amount) {
    return 'Those days have a higher goal: $amount more water a week in total.';
  }

  @override
  String get weekActivities => 'Your activities';

  @override
  String get activityAdd => 'Add an activity';

  @override
  String get activityEdit => 'Edit activity';

  @override
  String get activityDays => 'Which days?';

  @override
  String get activityEffort => 'How hard is it?';

  @override
  String get effortEasy => 'Light';

  @override
  String get effortMedium => 'Moderate';

  @override
  String get effortHard => 'Hard';

  @override
  String get activityTime => 'Start time';

  @override
  String get activityTimeBody => 'Get a reminder to drink before and after it.';

  @override
  String get activityTimeVaries => 'Varies';

  @override
  String get activityExtra => 'Added to the goal of that day';

  @override
  String get autoTitle => 'Raise it automatically';

  @override
  String get autoSteps => 'Follow my steps';

  @override
  String autoStepsBody(String steps, String amount) {
    return 'After $steps steps, every 1,000 more add $amount.';
  }

  @override
  String get autoHeat => 'Follow the weather';

  @override
  String get autoHeatBody =>
      'The goal goes up on days warmer than 24 °C (75 °F).';

  @override
  String heatToday(String degrees) {
    return 'Up to $degrees° today';
  }

  @override
  String get heatLoading => 'Checking the forecast';

  @override
  String get heatFailed => 'Couldn\'t get the forecast. Tap to try again.';

  @override
  String get heatCity => 'City';

  @override
  String get heatCityBody =>
      'Only the temperature of the city you pick is looked up. No location permission needed.';

  @override
  String get heatCityChoose => 'Choose';

  @override
  String get searchCity => 'Search for a city';

  @override
  String get noCity => 'No city with that name.';

  @override
  String get weatherCredit => 'Based on data from MET Norway';

  @override
  String get moreTitle => 'More than water';

  @override
  String get moreBody =>
      'Step counter, movement breaks, eye breaks and more. Turn on what you like.';

  @override
  String nextReminder(String time) {
    return 'Next reminder $time';
  }

  @override
  String get reminderByPlan => 'From your water plan';

  @override
  String reminderEvery(int minutes) {
    return 'Every $minutes minutes';
  }

  @override
  String get remindersOff => 'Reminders are off';

  @override
  String get remindersOffBody => 'Tap to turn them on';

  @override
  String get remindersPaused => 'Reminders are paused';

  @override
  String pausedUntil(String time) {
    return 'Back at $time';
  }

  @override
  String get pausedUntilTomorrow => 'Back tomorrow';

  @override
  String get remindersDone => 'That\'s it for today';

  @override
  String get remindersDoneBody => 'No more reminders';

  @override
  String nextTomorrow(String time) {
    return 'Next one tomorrow at $time';
  }

  @override
  String get pauseTitle => 'Pause reminders';

  @override
  String get pauseBody => 'For a meeting, a film or a nap.';

  @override
  String pauseHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String get pauseTomorrow => 'Until tomorrow';

  @override
  String breaksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count breaks',
      one: '1 break',
    );
    return '$_temp0';
  }

  @override
  String get noMoreToday => 'No more today';

  @override
  String nextAt(String time) {
    return 'Next at $time';
  }

  @override
  String get todayLower => 'today';

  @override
  String hoursShort(int hours) {
    return '$hours h';
  }

  @override
  String fastOf(int hours) {
    return 'goal $hours hours';
  }

  @override
  String get featuresBody =>
      'Turn on what suits you and leave the rest off. What you turn on shows up under Today.';

  @override
  String get featuresBreaks => 'Breaks';

  @override
  String get featuresTrack => 'Tracking';

  @override
  String get openSettings => 'Open settings';

  @override
  String get lastDays => 'Last 7 days';

  @override
  String get startNow => 'Start now';

  @override
  String get pauseLabel => 'Pause';

  @override
  String get sectionReminders => 'Reminders';

  @override
  String get remindMe => 'Remind me';

  @override
  String perDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reminders a day',
      one: '1 reminder a day',
    );
    return '$_temp0';
  }

  @override
  String timesADay(int count) {
    return '$count a day';
  }

  @override
  String get howOften => 'How often?';

  @override
  String get betweenHours => 'Between';

  @override
  String get fromTime => 'From';

  @override
  String get toTime => 'To';

  @override
  String get breakDoneTitle => 'Nice break';

  @override
  String get breakDoneBody => 'A glass of water goes well with it.';

  @override
  String get moveHero => 'Move for two minutes';

  @override
  String get moveHeroBody =>
      'Six easy moves. Standing up, at the office, without breaking a sweat.';

  @override
  String get eyesHero => 'Rest your eyes';

  @override
  String get eyesHeroBody =>
      'Every 20 minutes, look 6 metres (20 feet) away for 20 seconds.';

  @override
  String get stepsDenied =>
      'To count your steps, allow physical activity in the app\'s settings.';

  @override
  String get stepsUnsupported =>
      'This phone has no step counter, or its Google Play services are out of date.';

  @override
  String ofSteps(String goal) {
    return 'of $goal steps';
  }

  @override
  String get distance => 'Distance';

  @override
  String get energy => 'Energy burned';

  @override
  String get hourUnit => 'h';

  @override
  String get activeHours => 'Active hours';

  @override
  String get stepsByHour => 'By hour';

  @override
  String stepsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get stepGoal => 'Step goal';

  @override
  String get stepsStarted =>
      'Counting has started. Your steps show up here a few minutes later.';

  @override
  String get stepsNote =>
      'Your phone counts the steps, no account needed. Distance and energy are estimates.';

  @override
  String get startLabel => 'Start';

  @override
  String get durationLabel => 'Duration';

  @override
  String get breathNote => 'If you feel dizzy, stop and breathe normally.';

  @override
  String get wellDone => 'Well done';

  @override
  String get getReady => 'Get ready';

  @override
  String get breatheIn => 'Breathe in';

  @override
  String get breatheOut => 'Breathe out';

  @override
  String get breatheHold => 'Hold';

  @override
  String get weightNone => 'No entries yet';

  @override
  String get weightNoneBody =>
      'Add your first weight and follow the trend here.';

  @override
  String get weightMore => 'Trend chart, 30-day change and target weight';

  @override
  String get weightToday => 'Your weight today';

  @override
  String get weightAdd => 'Add weight';

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get last30Days => 'Last 30 days';

  @override
  String get toTarget => 'To target';

  @override
  String get weightTarget => 'Target weight';

  @override
  String get goalFits => 'Your water goal fits your weight';

  @override
  String get goalOff => 'Your water goal could use an update';

  @override
  String goalRange(String low, String high) {
    return 'For this weight, $low to $high is a good range.';
  }

  @override
  String get vitaminAdd => 'Add a vitamin';

  @override
  String get vitaminsNone => 'None added yet';

  @override
  String get vitaminsDone => 'All taken';

  @override
  String get vitaminsEmpty => 'Your list is empty';

  @override
  String get vitaminsEmptyBody =>
      'Add the vitamins or supplements you take and get a reminder on time.';

  @override
  String get vitaminHint => 'For example vitamin D';

  @override
  String get remindAt => 'Remind me at';

  @override
  String takenCount(int count) {
    return '$count taken';
  }

  @override
  String get vitaminsNote =>
      'This only reminds you. Ask your doctor what to take.';

  @override
  String get vitaminsMore => 'The free version keeps track of one vitamin.';

  @override
  String get fastStart => 'Start fast';

  @override
  String get fastEnd => 'End fast';

  @override
  String get fastReady => 'Start when you\'re ready';

  @override
  String get fastReached => 'Goal reached';

  @override
  String fastLeft(String duration) {
    return '$duration to go';
  }

  @override
  String get fastStarted => 'Started';

  @override
  String get fastGoalAt => 'Goal';

  @override
  String get fastHistory => 'Past fasts';

  @override
  String get fastNote =>
      'Intermittent fasting is not for you if you are under 18, pregnant or breastfeeding, or have had an eating disorder. If you have diabetes or take medication, talk to your doctor first. Stop if you feel unwell.';

  @override
  String get fastMore =>
      'The free version has the 12-hour fast and your last two entries.';

  @override
  String get unlockPlus => 'Unlock with Plus';

  @override
  String get aiOffline =>
      'You\'re offline. This summary was made on your phone.';

  @override
  String get aiDailyLimit =>
      'You\'ve used today\'s AI requests. This summary was made on your phone.';

  @override
  String get aiDeclined =>
      'The AI didn\'t answer this request. This summary was made on your phone.';

  @override
  String get aiTrialOver =>
      'This month\'s free use is gone. This summary was made on your phone.';

  @override
  String get aiFreeMonthly => 'Free once a month';

  @override
  String aiFreeAgain(String date) {
    return 'You\'ve used this month\'s free one. Next: $date';
  }

  @override
  String get aiUnavailable =>
      'The AI can\'t be reached right now. This summary was made on your phone.';

  @override
  String get consentTitle => 'Know what is sent';

  @override
  String get consentBody =>
      'For an analysis, a summary of your water log, the activities in your weekly plan, the photo you choose and any wishes you type go to our server and from there to our AI provider, Anthropic. Your daily step count is added if the step counter is on. Your name is never sent. AI can make mistakes.';

  @override
  String get consentAccept => 'Agree and continue';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get thisWeek => 'This week';

  @override
  String get lastWeek => 'Last week';

  @override
  String get earlier => 'Earlier';

  @override
  String get later => 'Later';

  @override
  String get insightsTitle => 'Worth noticing';

  @override
  String get toolsTitle => 'Tools';

  @override
  String get aiWeekTitle => 'Your week, analysed';

  @override
  String get aiMonthTitle => 'Your month, analysed';

  @override
  String aiBody(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString entries',
      one: '1 entry',
    );
    return 'Looks at $_temp0, finds your patterns and suggests changes you can apply with one tap.';
  }

  @override
  String aiTooEarly(int days) {
    return 'An analysis needs at least $days full days of entries.';
  }

  @override
  String get analyseWeek => 'Analyse the week';

  @override
  String get analyseMonth => 'Analyse the month';

  @override
  String get byPhone => 'Made on your phone';

  @override
  String get readAll => 'Read all';

  @override
  String get working1 => 'Reading your entries';

  @override
  String get working2 => 'Looking for patterns';

  @override
  String get working3 => 'Preparing suggestions';

  @override
  String get daysTitle => 'Days';

  @override
  String get calendarBody =>
      'The fuller the box, the closer to your goal. Tap a day for details.';

  @override
  String goalDaysOf(int reached, int days) {
    return 'Goal reached on $reached of $days days';
  }

  @override
  String get tapADay => 'Tap a day for details';

  @override
  String get statAverage => 'Daily average';

  @override
  String versusBefore(String percent) {
    return '$percent vs. before';
  }

  @override
  String get statGoalDays => 'Days on goal';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String statStreak(int best) {
    return 'Streak. Best is $best';
  }

  @override
  String get statTotal => 'Total';

  @override
  String get scoreTitle => 'Hydration score';

  @override
  String get scoreBody => 'Out of 100, from three things.';

  @override
  String get scoreGoal => 'Goal';

  @override
  String get scoreGoalBody => 'How much of your daily goal you drink';

  @override
  String get scoreRegular => 'Spread';

  @override
  String get scoreRegularBody => 'The longest gap between glasses';

  @override
  String get scoreSteady => 'Consistency';

  @override
  String get scoreSteadyBody => 'How alike your days are';

  @override
  String get scoreUnit => 'points';

  @override
  String get hoursTitle => 'When you drink';

  @override
  String hoursPeak(String from, String to) {
    return 'Mostly between $from and $to';
  }

  @override
  String get addToDay => 'Add to this day';

  @override
  String get noEntriesDay => 'No entries on this day.';

  @override
  String get weekReport => 'Weekly analysis';

  @override
  String get monthReport => 'Monthly analysis';

  @override
  String get analyseAgain => 'Analyse again';

  @override
  String get findingsTitle => 'Findings';

  @override
  String get nextTitle => 'What to do next';

  @override
  String writtenAt(String time) {
    return 'Written $time';
  }

  @override
  String get disclaimer => 'General information, not medical advice.';

  @override
  String get flagText => 'Wrong or inappropriate? Report it';

  @override
  String get flagDone => 'Thank you, we\'ll look into it.';

  @override
  String get flagFailed => 'Couldn\'t send it. Please try again later.';

  @override
  String adviceGoal(String amount) {
    return 'Set goal to $amount';
  }

  @override
  String adviceInterval(int minutes) {
    return 'Remind me every $minutes minutes';
  }

  @override
  String adviceQuiet(int minutes) {
    return 'Go quiet $minutes min before bed';
  }

  @override
  String get advicePlan => 'Make a water plan';

  @override
  String get apply => 'Apply';

  @override
  String get applied => 'Applied';

  @override
  String get planTitle => 'Personal water plan';

  @override
  String get planBody => 'A plan for your day, hour by hour';

  @override
  String get planActive => 'Your plan is active';

  @override
  String get planUse => 'Use this plan';

  @override
  String get planUsed => 'Your reminders now follow the plan';

  @override
  String planSummary(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count glasses',
      one: '1 glass',
    );
    return '$_temp0, $amount in total';
  }

  @override
  String get planChange => 'Change my wishes';

  @override
  String get planWorking => 'Preparing your plan';

  @override
  String get planHeadline => 'What are your days like?';

  @override
  String get planIntro =>
      'Based on your log, your bedtime and the wishes below.';

  @override
  String get planHint =>
      'For example: meetings at noon, workout in the evening';

  @override
  String get planCreate => 'Create plan';

  @override
  String get planCreateNew => 'Create a new plan';

  @override
  String get planCurrent => 'Your current plan';

  @override
  String get planDrop => 'Stop using the plan';

  @override
  String get wishDesk => 'I sit at a desk';

  @override
  String get wishNight => 'No waking up at night';

  @override
  String get wishNoon => 'I forget around noon';

  @override
  String get wishShift => 'I work shifts';

  @override
  String get measureTitle => 'Measure your glass';

  @override
  String get measureBody => 'Take a photo and find out how much it holds';

  @override
  String get measureHow =>
      'Photograph the empty glass or bottle from the side, with all of it in view.';

  @override
  String get measureWorking => 'Measuring';

  @override
  String get measureNotFound =>
      'I couldn\'t find a glass or bottle in the photo. Try a closer shot.';

  @override
  String get measureUnavailable => 'Measuring isn\'t available right now.';

  @override
  String get measureUnsure => 'A rough estimate. Adjust it if needed.';

  @override
  String get photoFailed => 'The photo couldn\'t be opened.';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get fromGallery => 'Choose from gallery';

  @override
  String get saveAsCup => 'Save as my glass';

  @override
  String cupSaved(String amount) {
    return 'Your glass is now $amount';
  }

  @override
  String get dailyGoal => 'Daily goal';

  @override
  String get goalCalcTitle => 'Work it out for me';

  @override
  String get suggested => 'Suggested';

  @override
  String get useThis => 'Use this';

  @override
  String get goalNote =>
      'A rule of thumb based on weight and activity. If you are pregnant or have a kidney or heart condition, follow your doctor\'s advice.';

  @override
  String get weight => 'Weight';

  @override
  String get activityLevel => 'How active are your days?';

  @override
  String get activity1 => 'Mostly sitting';

  @override
  String get activity2 => 'Some movement';

  @override
  String get activity3 => 'On my feet';

  @override
  String get activity4 => 'Regular workouts';

  @override
  String get waterReminders => 'Water reminders';

  @override
  String get whenTitle => 'When';

  @override
  String get awakeHours => 'Your waking hours';

  @override
  String get wakeTime => 'Wake up';

  @override
  String get sleepTime => 'Bedtime';

  @override
  String get autoLabel => 'Auto';

  @override
  String autoBody(int minutes) {
    return 'Based on your goal and glass: every $minutes minutes right now.';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get quietBeforeBed => 'Quiet before bed';

  @override
  String get quietBody =>
      'Moves your glasses earlier in the day, so you sleep through.';

  @override
  String get onTime => 'Right on time';

  @override
  String get onTimeBody =>
      'To save battery, Android may hold a reminder back for over half an hour. Turn this on to get it on the minute.';

  @override
  String get toneTitle => 'Tone';

  @override
  String get toneFunny => 'Funny';

  @override
  String get tonePlain => 'Plain';

  @override
  String get toneCoach => 'Coach';

  @override
  String get smartTitle => 'Smart behaviour';

  @override
  String get stopAtGoal => 'Stop once the goal is reached';

  @override
  String get skipAfterDrink => 'Skip if I just drank';

  @override
  String get saveStreak => 'Warn me in the evening if my streak is at risk';

  @override
  String get analysisReminder => 'Tell me when an analysis is ready';

  @override
  String get analysisReminderBody => 'On Mondays and on the first of the month';

  @override
  String get notifChannelName => 'Water reminders';

  @override
  String get notifChannelDesc => 'Reminders to drink water during the day.';

  @override
  String get notifExtrasName => 'Breaks and tracking';

  @override
  String get notifExtrasDesc =>
      'Reminders for movement, eyes, vitamins and fasting.';

  @override
  String get notifAnalysisName => 'Analyses';

  @override
  String get notifAnalysisDesc => 'When a weekly or monthly analysis is ready.';

  @override
  String get notifTitle => 'Time for water';

  @override
  String notifPlanTitle(String amount) {
    return 'Next glass: $amount';
  }

  @override
  String get notifMorningTitle => 'Good morning';

  @override
  String get notifMorningBody => 'Start the day with a glass of water.';

  @override
  String notifStreakTitle(int count) {
    return 'Your $count-day streak could end today';
  }

  @override
  String get notifStreakBody => 'There\'s still time to reach your goal.';

  @override
  String notifBeforeTitle(String activity) {
    return 'Coming up: $activity';
  }

  @override
  String get notifBeforeBody =>
      'A glass of water before you start will do you good.';

  @override
  String notifAfterTitle(String activity) {
    return '$activity done?';
  }

  @override
  String notifAfterBody(String amount) {
    return 'Put back what you lost. Today\'s goal has $amount extra for it.';
  }

  @override
  String notifActionDrink(String amount) {
    return 'I drank $amount';
  }

  @override
  String get notifActionSnooze => 'In 15 min';

  @override
  String get notifActionDone => 'Done';

  @override
  String get notifActionTaken => 'Taken';

  @override
  String get notifVitaminBody => 'It\'s time to take it.';

  @override
  String notifFastTitle(int hours) {
    return '$hours hours done';
  }

  @override
  String get notifFastBody =>
      'You reached your fasting goal. A glass of water is a good first step.';

  @override
  String get notifWeekTitle => 'Your weekly analysis is ready';

  @override
  String get notifWeekBody => 'See how last week went.';

  @override
  String get notifMonthTitle => 'Your monthly analysis is ready';

  @override
  String get notifMonthBody => 'See how last month went.';

  @override
  String get plusName => 'Bob Plus';

  @override
  String get plusTeaser => 'Every analysis, every feature, no ads';

  @override
  String get plusActive => 'You\'re a Plus member';

  @override
  String get plusActiveBody =>
      'Everything is unlocked. Thank you for your support.';

  @override
  String get plusWelcome => 'Welcome aboard';

  @override
  String get plusHeadline => 'Let your data guide you';

  @override
  String get plusHeadlineNoAi => 'Take care of your whole day';

  @override
  String get plusAnalysis => 'Weekly and monthly analysis';

  @override
  String get plusAnalysisBody =>
      'AI finds your patterns and suggests changes you apply with one tap.';

  @override
  String get plusPlan => 'Personal water plan';

  @override
  String get plusPlanBody =>
      'Reminders hour by hour, built around work and sleep.';

  @override
  String get plusWeekHeatBody =>
      'Weekly plan, weather and steps: your goal is worked out for each day.';

  @override
  String get plusMeasure => 'Measure by photo';

  @override
  String get plusModules => 'Breathing, weight, vitamins, intermittent fasting';

  @override
  String get plusModulesBody =>
      'Every breathing rhythm, the weight chart, any number of vitamins and intermittent fasts of up to 18 hours.';

  @override
  String get compareFree => 'Free';

  @override
  String compareAMonth(int count) {
    return '$count a month';
  }

  @override
  String compareActivities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities',
      one: '1 activity',
    );
    return '$_temp0';
  }

  @override
  String get compareModules =>
      'Breathing, weight, vitamins, intermittent fasting';

  @override
  String get compareBasic => 'Basic';

  @override
  String get compareAll => 'All';

  @override
  String get compareHeat => 'Goal follows the weather';

  @override
  String get compareNo => 'No';

  @override
  String get compareYes => 'Yes';

  @override
  String get plusNoAds => 'No ads';

  @override
  String get plusManage => 'Manage subscription';

  @override
  String get planMonthly => 'Monthly';

  @override
  String pricePerMonth(String price) {
    return '$price/month';
  }

  @override
  String startTrial(int days) {
    return 'Try $days days free';
  }

  @override
  String trialFirst(int days) {
    return 'First $days days';
  }

  @override
  String get trialThen => 'After that';

  @override
  String get subscribe => 'Subscribe';

  @override
  String termsTrial(int days, String price) {
    return '$days days free, then $price. Renews automatically until you cancel. Cancel any time in Google Play; cancel before the trial ends and you pay nothing.';
  }

  @override
  String termsPaid(String price) {
    return '$price. Renews automatically until you cancel. Cancel any time in Google Play.';
  }

  @override
  String get restore => 'Restore purchase';

  @override
  String get restoreNone =>
      'No active subscription found on this Google account.';

  @override
  String get purchaseFailed =>
      'The purchase wasn\'t completed. You haven\'t been charged.';

  @override
  String get storeUnavailable =>
      'Bob Plus can\'t be bought right now. Check your connection and Google Play, then try again.';

  @override
  String get storeRetry => 'Try again';

  @override
  String get purchasePending =>
      'Your payment is being processed. Bob Plus turns on by itself as soon as it goes through.';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'Phone language';

  @override
  String get sectionMore => 'More';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get unitTitle => 'Unit';

  @override
  String get tiltWater => 'Water follows the tilt of the phone';

  @override
  String get yourName => 'Your name';

  @override
  String get cupSize => 'Your glass';

  @override
  String get cupBody => 'The amount one tap adds.';

  @override
  String get addWidget => 'Add a home screen widget';

  @override
  String get exportData => 'Export your log (CSV)';

  @override
  String get privacyOptions => 'Ad privacy options';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get permissionTitle => 'Let\'s turn on reminders';

  @override
  String get permBullet1 => 'Only during your waking hours';

  @override
  String get permBullet2 => 'Quiet once you reach your goal';

  @override
  String get permBullet3 => 'Log a glass right from the notification';

  @override
  String get permissionAllow => 'Allow reminders';

  @override
  String get onbWelcomeTitle => 'This is Bob.';

  @override
  String get onbWelcomeBody =>
      'His tank fills up as you drink. Let\'s have it full by tonight.';

  @override
  String get onbStart => 'Get started';

  @override
  String get onbNameTitle => 'What\'s your name?';

  @override
  String get onbNameBody =>
      'It stays on your phone. Leave it empty if you like.';

  @override
  String get onbBodyTitle => 'How much water do you need?';

  @override
  String get onbBodyBody =>
      'Your daily goal depends on your weight and activity.';

  @override
  String get onbDayTitle => 'What does your day look like?';

  @override
  String get onbDayBody => 'Reminders only come between these hours.';

  @override
  String get onbExtras => 'Want these too?';

  @override
  String get onbPlanTitle => 'Your daily goal';

  @override
  String onbPlanTitleName(String name) {
    return '$name, your daily goal';
  }

  @override
  String onbPlanBody(int count, int minutes) {
    return 'That\'s about $count glasses a day. Expect a reminder every $minutes minutes while you\'re awake.';
  }

  @override
  String get onbFinish => 'Meet Bob';

  @override
  String get newsTitle => 'A fresh start';

  @override
  String get news1 =>
      'Bob is an octopus now. His tank fills up as you drink, to the brim at your goal.';

  @override
  String get news2 =>
      'Weekly and monthly analyses, and a water plan made for you.';

  @override
  String get news3 =>
      'With Plus, your goal follows your weekly plan, the weather and your steps.';

  @override
  String get news4 =>
      'Step counter, movement breaks and eye breaks. Turn them on under Features.';

  @override
  String get newsButton => 'Take a look';

  @override
  String get adaptiveTitle => 'A goal that follows your day';

  @override
  String get adaptiveBody =>
      'Gym days, hot weather, lots of steps: your goal goes up by itself.';

  @override
  String get adaptiveButton => 'See what Plus adds';

  @override
  String get adaptiveWeather => 'Weather';

  @override
  String get adaptiveSteps => 'Steps';

  @override
  String get plusWeekBody =>
      'Put gym, walks and work on their days. The goal goes up on those days, with a reminder before and after.';

  @override
  String get plusHeatBody =>
      'Pick your city. When it gets hot, your goal goes up with it.';

  @override
  String get plusStepsBody =>
      'The more you walk, the more water you need. The goal keeps up with your steps.';

  @override
  String get compareSteps => 'Goal follows your steps';

  @override
  String get nudgeWidgetTitle => 'Your water on the home screen';

  @override
  String get nudgeWidgetBody =>
      'See where you are without opening the app, and add a glass with one tap.';

  @override
  String get nudgeWidgetButton => 'Add to home screen';

  @override
  String get nudgePlusButton => 'Discover Plus';

  @override
  String get planCardTitle => 'Make a water plan for your week';

  @override
  String get planCardBody =>
      'Pick your active days. The water goal goes up on those days by itself.';

  @override
  String get planCardButton => 'Let\'s make my plan';

  @override
  String get planCardReady => 'Your plan is waiting';

  @override
  String get planCardOpen => 'Open my plan';

  @override
  String get planTryTitle => 'Tap an activity';

  @override
  String get planTryBody => 'See right away how your week changes.';

  @override
  String get planQuick => 'What\'s in your week?';

  @override
  String get planQuickBody => 'You can change the days and the length later.';

  @override
  String get planPreview =>
      'You\'re trying it out. Your goal follows the plan with Plus.';

  @override
  String get exampleTitle => 'Try out a day';

  @override
  String get exampleBody =>
      'Your steps and the weather count too. Move the sliders.';

  @override
  String exampleSteps(String steps) {
    return '$steps steps';
  }

  @override
  String get exampleTotal => 'That day\'s goal';

  @override
  String nudgePlusTitle(String name) {
    return '$name, this is for you';
  }

  @override
  String get nudgePlusTitleNoName => 'This is for you';

  @override
  String nudgePlusStreak(int count) {
    return 'You have reached your goal $count days in a row. Plus suits you.';
  }

  @override
  String get nudgePlusBody =>
      'You drink the water, Plus takes care of the rest.';

  @override
  String get passYou => 'Made for you';

  @override
  String get perkWeek => 'A goal that fits your week';

  @override
  String get perkWeather => 'Adjusts to the weather';

  @override
  String get perkAll => 'Every feature';

  @override
  String get fastIntroTitle => 'Water is fine, food waits';

  @override
  String get fastIntroBody =>
      'For some hours of the day you don\'t eat, for the rest you eat as usual. You never stop drinking water.';

  @override
  String fastPlan(int hours, int rest) {
    return '$hours hours without food, $rest hours to eat';
  }

  @override
  String get fastLevel12 => 'Good to start with. You sleep through most of it.';

  @override
  String get fastLevel14 => 'The next step once 12 hours feel easy.';

  @override
  String get fastLevel16 =>
      'The best known pattern. Most people skip breakfast.';

  @override
  String get fastLevel18 =>
      'A long stretch. Get used to the shorter ones first.';

  @override
  String get fastBarFast => 'No food, water is fine';

  @override
  String get fastBarEat => 'Time to eat';

  @override
  String fastExample(String from, String to) {
    return 'Example: last bite at $from, next meal at $to.';
  }

  @override
  String get fastHoursTitle => 'While you fast';

  @override
  String get fastYes => 'Fine';

  @override
  String get fastYesList => 'Water\nSparkling water\nPlain tea\nBlack coffee';

  @override
  String get fastNo => 'Can wait';

  @override
  String get fastNoList => 'Food and snacks\nMilk\nJuice\nSweet drinks';

  @override
  String get fastNotTitle => 'Often mixed up';

  @override
  String get fastNotRamadan => 'Not a Ramadan fast';

  @override
  String get fastNotRamadanBody =>
      'During Ramadan you don\'t drink by day either. Here water is always fine.';

  @override
  String get fastNotWater => 'Not a water fast';

  @override
  String get fastNotWaterBody =>
      'On a water fast people have nothing but water for days. Here you eat every day, only at set hours.';

  @override
  String get fastDrink => 'Keep drinking water';

  @override
  String get notifEmptyTitle => 'Nothing to drink today?';

  @override
  String get notifGoalTitle => 'Goal reached!';

  @override
  String get notifGoalBody =>
      'Bob\'s tank is full to the brim. See you tomorrow.';
}
