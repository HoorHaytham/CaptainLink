// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get loadErrorTitle => 'Couldn\'t load this';

  @override
  String get loadErrorBody => 'Check your connection and try again.';

  @override
  String get proFeature =>
      'Pro feature. Switch plans in Profile → Subscription.';

  @override
  String get packageTitle => 'Session package';

  @override
  String get packageNew => 'New package';

  @override
  String get packageSessions => 'Sessions in the package';

  @override
  String get packageUsedUp => 'All sessions used. Start a new package?';

  @override
  String get assessmentNew => 'New assessment';

  @override
  String get assessmentEdit => 'Edit assessment';

  @override
  String get assessmentNone => 'No assessments yet';

  @override
  String get assessmentDate => 'Date';

  @override
  String get metricWeight => 'Weight';

  @override
  String get metricBodyFat => 'Body fat';

  @override
  String get metricMuscle => 'Muscle mass';

  @override
  String get metricWaist => 'Waist';

  @override
  String get metricHips => 'Hips';

  @override
  String get metricChest => 'Chest';

  @override
  String get metricArm => 'Arm';

  @override
  String get metricThigh => 'Thigh';

  @override
  String get assessmentTemplate => 'Measurements';

  @override
  String get assessmentCustom => 'Custom results';

  @override
  String get assessmentAddCustom => 'Add a result';

  @override
  String get resultValue => 'Value';

  @override
  String get resultUnit => 'Unit';

  @override
  String get assessmentFile => 'Report file (PDF or image)';

  @override
  String get assessmentAttach => 'Attach file';

  @override
  String get assessmentOpenFile => 'Open report';

  @override
  String get assessmentPhotos => 'Photos';

  @override
  String get assessmentDeleteTitle => 'Delete this assessment?';

  @override
  String get assessmentDeleteBody =>
      'Its results, report and photos are removed for you and your client.';

  @override
  String get assessmentEmpty => 'Add at least one result or a file.';

  @override
  String get assessmentFromFile => 'From file';

  @override
  String get vsLast => 'vs last';

  @override
  String get fileTooBig => 'That file is too big (max 10 MB).';

  @override
  String get couldNotOpen => 'Couldn\'t open the file.';

  @override
  String get clientSettings => 'Client settings';

  @override
  String get pauseClient => 'Pause client';

  @override
  String get resumeClient => 'Resume client';

  @override
  String get pauseExplain =>
      'Paused clients keep their plan and history, read-only, and free a seat on your plan.';

  @override
  String get pausedBanner =>
      'Paused: read-only for now. Your coach can resume it.';

  @override
  String get paused => 'Paused';

  @override
  String get subscription => 'Subscription';

  @override
  String get subscriptionNote =>
      'Course version: no real payments, switching is free.';

  @override
  String tierClients(int max) {
    return 'Up to $max active clients';
  }

  @override
  String get tierNoLimit => 'No client limit';

  @override
  String get tierFeaturesFree => 'Plans, logging, chat, exercise library';

  @override
  String get tierFeaturesPaid =>
      'Everything in Free + AI summaries, assessments, session packages';

  @override
  String get tierCurrent => 'Current plan';

  @override
  String tierSwitch(String tier) {
    return 'Switch to $tier';
  }

  @override
  String tierChanged(String tier) {
    return 'You\'re on $tier now.';
  }

  @override
  String get downgradeTitle => 'Choose who stays active';

  @override
  String downgradeBody(String tier, int max) {
    return '$tier allows $max active clients. The others are paused: they keep their plan and history, read-only.';
  }

  @override
  String downgradeConfirm(int count) {
    return 'Pause $count and switch';
  }

  @override
  String get aiSummary => 'AI weekly summary';

  @override
  String get aiProOnly =>
      'Pro feature: Gemini reads this client\'s week and tells you what to focus on.';

  @override
  String get aiWrite => 'Write this week\'s summary';

  @override
  String get aiRewrite => 'Write again';

  @override
  String get aiWriting => 'Gemini is writing…';

  @override
  String get aiWins => 'Wins';

  @override
  String get aiStalled => 'Stalled';

  @override
  String get aiFocus => 'Focus next week';

  @override
  String get aiFailed => 'Couldn\'t write the summary. Try again.';

  @override
  String get aiBusy => 'The AI is busy. Try again in a minute.';

  @override
  String get aiPrivacy =>
      'Only numbers and exercise names are sent to the AI, never names.';

  @override
  String get open => 'Open';

  @override
  String get nudge => 'Nudge';

  @override
  String get nudgeSent => 'Nudge sent';

  @override
  String get sendTestPush => 'Send me a test notification';

  @override
  String get appTitle => 'CaptainLink';

  @override
  String get tabClients => 'Clients';

  @override
  String get tabLibrary => 'Library';

  @override
  String get tabChat => 'Chat';

  @override
  String get tabProfile => 'Profile';

  @override
  String get tabHome => 'Home';

  @override
  String get tabPlan => 'Plan';

  @override
  String get tabProgress => 'Progress';

  @override
  String get logIn => 'Log in';

  @override
  String get signUp => 'Sign up';

  @override
  String get welcome => 'Your coach, your plan, live.';

  @override
  String get signOut => 'Sign out';

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String comingSoon(int step) {
    return 'Coming in step $step';
  }

  @override
  String get name => 'Name';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get noAccount => 'New here? Create an account';

  @override
  String get haveAccount => 'Already have an account? Log in';

  @override
  String get createAccount => 'Create your account';

  @override
  String get iAmA => 'I am a';

  @override
  String get roleCoach => 'Coach';

  @override
  String get roleClient => 'Client';

  @override
  String get errNameEmpty => 'Enter your name';

  @override
  String get errEmailInvalid => 'Enter a valid email';

  @override
  String get errPasswordShort => 'At least 6 characters';

  @override
  String get enterEmailFirst => 'Type your email above first';

  @override
  String resetSent(String email) {
    return 'Reset link sent to $email';
  }

  @override
  String get authErrEmailInUse => 'An account with this email already exists';

  @override
  String get authErrWrongLogin => 'Wrong email or password';

  @override
  String get authErrWeakPassword => 'Password is too weak';

  @override
  String get authErrNetwork => 'No internet connection';

  @override
  String get authErrTooMany => 'Too many tries. Wait a minute and try again';

  @override
  String get authErrGeneric => 'Something went wrong. Try again';

  @override
  String get editName => 'Edit name';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get loadingAccount => 'Loading your account…';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get addPhoto => 'Add photo (optional)';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get photoUploadFailed => 'Couldn\'t upload the photo. Try again';

  @override
  String get ok => 'OK';

  @override
  String get addClient => 'Add client';

  @override
  String get clientType => 'Client type';

  @override
  String get typeInGym => 'In-gym';

  @override
  String get typeRemote => 'Remote';

  @override
  String get typeInGymHint => 'You run the sessions. They don\'t see the plan.';

  @override
  String get typeRemoteHint => 'They get the full plan and log workouts alone.';

  @override
  String get weeklyTarget => 'Sessions per week';

  @override
  String get weekStartsOn => 'Week starts on';

  @override
  String get inviteHow => 'How to invite';

  @override
  String get inviteByQr => 'QR code';

  @override
  String get inviteByEmail => 'Email';

  @override
  String get clientEmail => 'Client\'s email';

  @override
  String get createInvite => 'Create invite';

  @override
  String inviteSentTo(String email) {
    return 'Invite sent to $email. They\'ll see it when they log in.';
  }

  @override
  String get scanToJoin => 'Ask your client to scan this in CaptainLink';

  @override
  String get pendingInvites => 'Pending invites';

  @override
  String get qrInvite => 'QR invite';

  @override
  String get cancelInvite => 'Cancel invite';

  @override
  String clientCount(int count, int max, String tier) {
    return '$count of $max clients · $tier';
  }

  @override
  String clientCountUnlimited(int count, String tier) {
    return '$count clients · $tier';
  }

  @override
  String get limitReachedTitle => 'Client limit reached';

  @override
  String limitReachedBody(String tier, int max) {
    return 'Your $tier plan allows $max active clients. Pause a client or upgrade to add more.';
  }

  @override
  String get noClientsYet =>
      'No clients yet. Tap \"Add client\" to invite your first one.';

  @override
  String get noClientsInFilter => 'No clients here.';

  @override
  String get filterAll => 'All';

  @override
  String get filterBehind => 'Behind';

  @override
  String get noSessionSet => 'No session set';

  @override
  String nextSession(String when) {
    return 'Next: $when';
  }

  @override
  String lastWorkout(String when) {
    return 'Last workout: $when';
  }

  @override
  String get noWorkoutsYet => 'No workouts yet';

  @override
  String daysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days ago',
      one: 'yesterday',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String get tabOverview => 'Overview';

  @override
  String get tabHistory => 'History';

  @override
  String get tabAssessments => 'Assessments';

  @override
  String get tabPackage => 'Session pack';

  @override
  String get thisWeek => 'This week';

  @override
  String get noPlanYet => 'No plan yet';

  @override
  String get edited => 'Edited';

  @override
  String setsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String get noPackageYet => 'No package yet';

  @override
  String packageLeft(int left, int total) {
    return '$left of $total sessions left';
  }

  @override
  String get invitesForYou => 'Invites for you';

  @override
  String inviteFrom(String coach) {
    return '$coach invited you';
  }

  @override
  String get accept => 'Accept';

  @override
  String get scanCoachQr => 'Scan your coach\'s QR';

  @override
  String get pointCamera => 'Point the camera at your coach\'s QR code';

  @override
  String joinCoachTitle(String coach) {
    return 'Join $coach?';
  }

  @override
  String joined(String coach) {
    return 'You\'re now linked with $coach';
  }

  @override
  String get joinFailed =>
      'Couldn\'t join. The invite may be used already, or your coach is full.';

  @override
  String get notAnInvite => 'That QR code isn\'t a CaptainLink invite';

  @override
  String get inviteGone => 'This invite was used or cancelled';

  @override
  String get myCoach => 'Your coach';

  @override
  String get libraryBrowse => 'Library';

  @override
  String get searchExercises => 'Search exercises';

  @override
  String get libraryOffline => 'Offline: showing saved exercises';

  @override
  String get libraryLoadFailed =>
      'Couldn\'t load exercises. Check your connection.';

  @override
  String get retry => 'Retry';

  @override
  String get noExercisesFound => 'No exercises found';

  @override
  String get newExercise => 'New exercise';

  @override
  String get exerciseName => 'Exercise name';

  @override
  String get bodyPart => 'Body part';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String deleteExerciseTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteExerciseBody => 'Plans that already use it keep their copy.';

  @override
  String get delete => 'Delete';

  @override
  String get targetMuscles => 'Target muscles';

  @override
  String get equipment => 'Equipment';

  @override
  String get howToDoIt => 'How to do it';

  @override
  String get customTag => 'Custom';

  @override
  String get nameTooLong => 'Max 60 characters';

  @override
  String get fieldRequired => 'Required';

  @override
  String get buildPlan => 'Build a plan';

  @override
  String get newPlan => 'New plan';

  @override
  String get addDay => 'Add day';

  @override
  String get dayName => 'Day name';

  @override
  String get renameDay => 'Rename day';

  @override
  String dayNumber(int n) {
    return 'Day $n';
  }

  @override
  String deleteDayTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteDayBody =>
      'Its exercises leave the plan. Past sessions stay in history.';

  @override
  String get longPressDaysHint => 'Long-press a day to add or delete days';

  @override
  String get noDaysYet => 'No training days yet. Add the first one.';

  @override
  String get noExercisesInDay => 'No exercises yet. Tap \"Add exercise\".';

  @override
  String get addExercise => 'Add exercise';

  @override
  String get addToDay => 'Add to day';

  @override
  String exercisesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n exercises',
      one: '1 exercise',
      zero: 'No exercises',
    );
    return '$_temp0';
  }

  @override
  String get sets => 'Sets';

  @override
  String get reps => 'Reps';

  @override
  String get time => 'Time';

  @override
  String get rest => 'Rest';

  @override
  String get weightKg => 'kg';

  @override
  String get repFrom => 'From';

  @override
  String get repTo => 'To';

  @override
  String get seconds => 'Seconds';

  @override
  String get typeRepRange => 'Rep range';

  @override
  String get typeFixedReps => 'Fixed reps';

  @override
  String get typeTime => 'Time';

  @override
  String get repRangeHint =>
      'Only rep-range exercises can level up (suggest a heavier weight).';

  @override
  String get bestsHint =>
      'This type tracks personal bests instead of level ups.';

  @override
  String get supersetWithNext => 'Superset with next';

  @override
  String get superset => 'Superset';

  @override
  String get exerciseDetails => 'Exercise details';

  @override
  String get youtubeLink => 'YouTube link (optional)';

  @override
  String get notYoutube => 'That isn\'t a YouTube link';

  @override
  String get remove => 'Remove';

  @override
  String get noWeight => 'No weight';

  @override
  String get saveFailed =>
      'Couldn\'t save. Check your connection and try again.';

  @override
  String get unsavedTitle => 'Leave without saving?';

  @override
  String get unsavedBody => 'Your changes to this plan will be lost.';

  @override
  String get leave => 'Leave';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get startSession => 'Start session';

  @override
  String get resumeSession => 'Resume session';

  @override
  String get otherDay => 'Other day';

  @override
  String get pickDay => 'Pick a day';

  @override
  String nextUpDay(String day) {
    return 'Next: $day';
  }

  @override
  String liveSession(String day) {
    return 'Live now: $day';
  }

  @override
  String get watch => 'Watch';

  @override
  String get finishSession => 'Finish session';

  @override
  String get finishTitle => 'Finish this session?';

  @override
  String get finishBody => 'Today ticks on the week calendar for both of you.';

  @override
  String get finished => 'Finished';

  @override
  String get colSet => 'Set';

  @override
  String get colKg => 'kg';

  @override
  String get colReps => 'Reps';

  @override
  String get colTime => 'Time';

  @override
  String get restLabel => 'Rest';

  @override
  String get plus15 => '+15 s';

  @override
  String get skip => 'Skip';

  @override
  String get levelUp => 'Level up';

  @override
  String get goHeavier => 'Hit the top last time: go heavier';

  @override
  String get notes => 'Notes';

  @override
  String upNext(String name, int n) {
    return 'Up next: $name · set $n';
  }

  @override
  String get allSetsDone => 'All sets done. Tap Finish when you\'re ready.';

  @override
  String get noSetsYet => 'No sets yet. They appear here as they\'re logged.';

  @override
  String get inProgress => 'In progress';

  @override
  String get edit => 'Edit';

  @override
  String get locked => 'Locked: more than 24 h ago';

  @override
  String get editingFinished =>
      'Editing a finished session. Changes are marked \"Edited\".';

  @override
  String get startFailed => 'Couldn\'t start. Check your connection.';

  @override
  String get todayWorkout => 'Today\'s workout';

  @override
  String get statSessions => 'Sessions';

  @override
  String get levelUps => 'Level ups';

  @override
  String get statStreak => 'Week streak';

  @override
  String get recentSessions => 'Recent sessions';

  @override
  String get yourPlan => 'Your plan';

  @override
  String get inGymPlanNote =>
      'Your coach keeps your plan. Every session you do together shows here.';

  @override
  String get noSessionsYet => 'No sessions yet.';

  @override
  String get noCoachYet => 'Join a coach first: scan their QR on Home.';

  @override
  String get personalBests => 'Personal bests';

  @override
  String get trends => 'Trends';

  @override
  String get levelUpCardEmpty =>
      'Hit the top of a rep range and you level up: time for a heavier weight.';

  @override
  String levelUpCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n level ups',
      one: '1 level up',
    );
    return '$_temp0';
  }

  @override
  String get noProgressYet =>
      'Finish a few sessions and your progress shows here.';

  @override
  String get progressPhotos => 'Progress photos';

  @override
  String get photosPrivateNote =>
      'Private: only you see these until you send one to your coach.';

  @override
  String get sendToCoach => 'Send to coach';

  @override
  String get unsend => 'Stop sharing';

  @override
  String get sentToCoach => 'Sent to coach';

  @override
  String get deletePhoto => 'Delete photo';

  @override
  String get deletePhotoBody =>
      'This photo is deleted for good, also from your coach\'s view.';

  @override
  String get addProgressPhoto => 'Add photo';

  @override
  String get typeMessage => 'Message';

  @override
  String get send => 'Send';

  @override
  String get voiceNote => 'Voice note';

  @override
  String recording(String time) {
    return 'Recording… $time';
  }

  @override
  String get micDenied => 'Allow the microphone to send voice notes.';

  @override
  String get sendPhoto => 'Photo';

  @override
  String get setSessionTime => 'Set session time';

  @override
  String get sendWorkoutDay => 'Send workout day';

  @override
  String get sessionCardTitle => 'Next session';

  @override
  String get confirmSession => 'Confirm';

  @override
  String get sessionConfirmed => 'Confirmed';

  @override
  String get waitingForClient => 'Waiting for your client to confirm';

  @override
  String get deleteForBoth => 'Delete for both of you?';

  @override
  String get noMessagesYet => 'No messages yet. Say hi!';

  @override
  String get chatReadOnly => 'This link is paused: chat is read-only.';

  @override
  String get sendFailed => 'Couldn\'t send. Check your connection.';

  @override
  String workoutDayCard(String day) {
    return 'Workout: $day';
  }

  @override
  String get sessionDoneTitle => 'Session finished';

  @override
  String minutesCount(int n) {
    return '$n min';
  }

  @override
  String get logASetFirst => 'Log at least one set to finish.';

  @override
  String doneToday(String day) {
    return 'Done today: $day';
  }

  @override
  String get startAnother => 'Start another';

  @override
  String get startAnotherTitle => 'Start a second session today?';

  @override
  String get startAnotherBody =>
      'A session was already finished today. A new one counts as another session.';

  @override
  String letsGo(String name) {
    return 'Let\'s go, $name!';
  }

  @override
  String dayTrainToday(String time) {
    return 'Training today at $time';
  }

  @override
  String get dayWorkoutReady => 'Today\'s workout is ready';

  @override
  String get dayDoneToday => 'Great work today 💪';

  @override
  String get dayWeekDone => 'Week goal reached. Well done!';

  @override
  String get dayRest => 'Rest day. Recover well.';

  @override
  String weekTargetLine(int n, String day) {
    return '$n per week · starts $day';
  }

  @override
  String get newSet => 'New';

  @override
  String lastShort(String value) {
    return 'Last: $value';
  }

  @override
  String setsProgress(int done, int total) {
    return '$done of $total sets done';
  }

  @override
  String get upNextTitle => 'Up next';

  @override
  String setXofY(int n, int of) {
    return 'Set $n of $of';
  }

  @override
  String levelUpMoment(String name) {
    return 'Level up! $name';
  }

  @override
  String get restingNow => 'Resting';

  @override
  String get planSavedShort => 'Plan saved ✓';

  @override
  String get updatedToday => 'Updated today';

  @override
  String updatedOn(String date) {
    return 'Updated $date';
  }

  @override
  String get editDay => 'Edit day';

  @override
  String get linkSuperset => 'Superset with next';

  @override
  String get unlinkSuperset => 'Unlink superset';

  @override
  String get repRangeShort => 'Range';

  @override
  String get fixedShort => 'Fixed';

  @override
  String get timeShort => 'Time';

  @override
  String get statDuration => 'Duration';

  @override
  String get statSets => 'Sets';

  @override
  String get statVolume => 'Volume';

  @override
  String bestSetLabel(String value) {
    return 'Best $value';
  }

  @override
  String vsLastKg(String kg) {
    return '$kg kg vs last';
  }

  @override
  String vsLastReps(String n) {
    return '$n reps vs last';
  }

  @override
  String get vsLastSame => 'Same as last';

  @override
  String get firstTime => 'First time';

  @override
  String get coachNote => 'Note';

  @override
  String progressPhotoCard(String date) {
    return '📸 Progress photo · $date';
  }

  @override
  String get photoNoLongerShared => 'Photo no longer shared';

  @override
  String get chatMedia => 'Media';

  @override
  String get noMediaYet => 'Nothing here yet.';

  @override
  String get aiFocusThisWeek => 'Focus for the rest of this week';

  @override
  String aiCovers(String week, String when) {
    return 'Week of $week · written $when';
  }

  @override
  String get stepsEnglish => 'English';

  @override
  String get stepsHidden => 'Hidden from the client';

  @override
  String get stepsShow => 'Show \"How to do it\" to the client';

  @override
  String get stepsYours => 'Your steps (optional)';

  @override
  String get stepsHint => 'Empty = the library\'s English steps';

  @override
  String get warmupTitle => 'Warm-up · dynamic';

  @override
  String get cooldownTitle => 'Cool-down · static';

  @override
  String get warmupShort => 'Warm-up';

  @override
  String get cooldownShort => 'Cool-down';

  @override
  String get addStretch => 'Add stretch';

  @override
  String get useSavedSet => 'Use a saved set';

  @override
  String get saveSet => 'Save this set';

  @override
  String get saveToWorkouts => 'Save to my workouts';

  @override
  String get savedToWorkouts => 'Saved to My workouts';

  @override
  String get librarySaved => 'Saved';

  @override
  String get savedDays => 'Workout days';

  @override
  String get savedWarmups => 'Warm-ups';

  @override
  String get savedCooldowns => 'Cool-downs';

  @override
  String get newDayTitle => 'New day';

  @override
  String get blankDay => 'Blank day';

  @override
  String get fromMyWorkouts => 'From my workouts';

  @override
  String get noSavedYet =>
      'Nothing saved yet. In a plan, save a day or a stretch set to reuse it for other clients.';

  @override
  String get noStretchesYet => 'Optional: add stretches here.';

  @override
  String get introSkip => 'Skip';

  @override
  String get introNext => 'Next';

  @override
  String get introStart => 'Let\'s start';

  @override
  String introCoachTitle1(String name) {
    return 'Welcome, Captain $name';
  }

  @override
  String get introCoachBody1 =>
      'CaptainLink keeps all your clients in one place: their plans, sessions and progress.';

  @override
  String get introCoachTitle2 => 'Invite your clients';

  @override
  String get introCoachBody2 =>
      'Show a QR code in the gym, give them a short code, or invite them by email. No phone numbers needed.';

  @override
  String get introCoachTitle3 => 'Build their plan';

  @override
  String get introCoachBody3 =>
      'Days, exercises, warm-up and cool-down. Save a day once and reuse it for any client.';

  @override
  String get introCoachTitle4 => 'Log sessions live';

  @override
  String get introCoachBody4 =>
      'Tick each set and your client sees it on their phone as it happens, with level ups and rest time.';

  @override
  String introClientTitle1(String name) {
    return 'Welcome, $name';
  }

  @override
  String get introClientBody1 =>
      'CaptainLink connects you with your coach: your sessions, your week and your progress, always up to date.';

  @override
  String get introClientTitle2 => 'Join your coach';

  @override
  String get introClientBody2 =>
      'Scan your coach\'s QR code or type their invite code. Invites sent to your email show up on Home.';

  @override
  String get introClientTitle3 => 'Train together';

  @override
  String get introClientBody3 =>
      'During a session, every set appears live on your phone. Your week ticks itself.';

  @override
  String get introClientTitle4 => 'Stay in touch';

  @override
  String get introClientBody4 =>
      'Chat, voice notes and progress photos. Your photos stay private until you send them.';

  @override
  String get close => 'Close';

  @override
  String get orTypeCode =>
      'No app yet? They can install CaptainLink, sign up as a client and type this code:';

  @override
  String get inviteCode => 'Invite code';

  @override
  String codeLabel(String code) {
    return 'Code $code';
  }

  @override
  String waitingFor(String type) {
    return 'Waiting · $type';
  }

  @override
  String get haveCode => 'Have an invite code?';

  @override
  String get join => 'Join';

  @override
  String get copied => 'Copied';

  @override
  String get noInviteForCode =>
      'No open invite with this code. Check it with your coach.';

  @override
  String get editPhotoSteps => 'Edit photo & steps';

  @override
  String get myPhoto => 'My photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get mySteps => 'My steps';

  @override
  String get myStepsHelp =>
      'Any language. Each line is a step. Copied into plans when you add this exercise.';

  @override
  String get splashQuote1 => 'One more rep than last time.';

  @override
  String get splashQuote2 => 'Every set counts.';

  @override
  String get splashQuote3 => 'Stronger than last week.';

  @override
  String get splashQuote4 => 'Show up. Your coach sees every rep.';

  @override
  String get splashQuote5 => 'Small steps, every week.';

  @override
  String get accountNotLoading => 'Your account didn\'t load.';

  @override
  String get removeClient => 'Remove client';

  @override
  String removeClientTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get removeClientBody =>
      'They leave your list and free a spot in your plan. Their sessions, chat and assessments stay saved, and you can invite them again later.';

  @override
  String clientRemoved(String name) {
    return '$name was removed';
  }

  @override
  String get accountGone =>
      'This account doesn\'t exist any more. Log in with another one or create a new account.';

  @override
  String get accountNoProfile =>
      'This account isn\'t finished: its profile is missing. Tap Create an account and sign up again with the same email and password.';

  @override
  String get editExercise => 'Edit exercise';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get videoTitle => 'Video';

  @override
  String get videoLink => 'Video link (YouTube or any link)';

  @override
  String get notALink => 'Paste a full link that starts with https://';

  @override
  String get addVideo => 'Add a video (up to 1 min)';

  @override
  String get changeVideo => 'Change video';

  @override
  String get removeVideo => 'Remove video';

  @override
  String get recordVideo => 'Record a video';

  @override
  String videoReady(String mb) {
    return 'New video ($mb MB), uploads when you save';
  }

  @override
  String get videoUploaded => 'Your video';

  @override
  String get videoTooBig => 'That video is over 50 MB. Pick a shorter one.';

  @override
  String get uploadingVideo => 'Uploading video…';

  @override
  String get bodyPartHelp => 'Pick one or type your own';

  @override
  String get watchVideo => 'Watch video';

  @override
  String get openVideoLink => 'Watch on YouTube';

  @override
  String get openLink => 'Open video link';

  @override
  String get cantOpenLink => 'Couldn\'t open the link.';

  @override
  String get next => 'Next';

  @override
  String get tourDone => 'Got it';

  @override
  String tourCount(int n, int total) {
    return '$n of $total';
  }

  @override
  String get takeTour => 'Take the tour';

  @override
  String get tourInviteTitle => 'Invite your clients';

  @override
  String get tourInviteBody =>
      'Show a QR code in the gym, share a short code, or invite by email. No phone numbers needed.';

  @override
  String get tourFiltersTitle => 'Find clients fast';

  @override
  String get tourFiltersBody =>
      'Filter in-gym or remote clients, or see who is behind this week and nudge them.';

  @override
  String get tourClientPageTitle => 'Each client\'s page';

  @override
  String get tourClientPageBody =>
      'Tap a client to build their plan, start a live session, set the next session, and keep assessments and packages.';

  @override
  String get tourSearchTitle => '1,300+ exercises';

  @override
  String get tourSearchBody =>
      'Search by name or filter by body part. Your own exercises show first.';

  @override
  String get tourExerciseTitle => 'Make it yours';

  @override
  String get tourExerciseBody =>
      'Tap an exercise to see it move. The pencil lets you add your photo, a video, a description and your own steps.';

  @override
  String get tourNewExerciseTitle => 'Your own exercises';

  @override
  String get tourNewExerciseBody =>
      'Missing a move? Add it with a name in any language, a photo and a video.';

  @override
  String get tourSavedTitle => 'Saved workouts';

  @override
  String get tourSavedBody =>
      'Save a day or a warm-up once and reuse it for any client.';

  @override
  String get tourChatTitle => 'Chat';

  @override
  String get tourChatBodyCoach =>
      'Message each client: photos, voice notes, session times and workout days.';

  @override
  String get tourResearchTitle => 'Research';

  @override
  String get tourResearchBody =>
      'The newest exercise and health studies. Tap one to read it on PubMed; pull down to refresh.';

  @override
  String get tourChatBodyClient =>
      'Message your coach, send voice notes and confirm session times.';

  @override
  String get tourSettingsTitle => 'Your way';

  @override
  String get tourSettingsBody =>
      'Switch between Arabic and English, light and dark.';

  @override
  String get tourHomeTitle => 'Your home';

  @override
  String get tourHomeBody =>
      'Today\'s workout, your session time and your week\'s goal all live here.';

  @override
  String get tourJoinTitle => 'Join your coach';

  @override
  String get tourJoinBody =>
      'Your coach can invite your email: the invite appears right here, just tap Accept. Or scan their QR code, or type the short code they gave you.';

  @override
  String get tourPlanTitle => 'Your plan';

  @override
  String get tourPlanBody =>
      'Your coach\'s plan, day by day, with how to do each exercise.';

  @override
  String get tourProgressTitle => 'Your progress';

  @override
  String get tourProgressBody =>
      'Level ups, personal bests and private progress photos you choose to share.';

  @override
  String tierPrice(String price) {
    return '$price EGP / month';
  }

  @override
  String get needsYou => 'Needs you';

  @override
  String needNoPlan(String name) {
    return '$name has no plan yet';
  }

  @override
  String needNoTime(String name) {
    return '$name has no session time';
  }

  @override
  String get needBuild => 'Build plan';

  @override
  String get needSetTime => 'Set time';

  @override
  String get joinTitle => 'Join your coach';

  @override
  String joinWait(String email) {
    return 'Wait for an invite: when your coach invites $email, it shows up right here.';
  }

  @override
  String get joinOr => 'Or join now:';

  @override
  String planComing(String name) {
    return '$name is preparing your plan';
  }

  @override
  String get planComingBody => 'It shows up here as soon as it\'s saved.';

  @override
  String get tourNeedsTitle => 'Needs you';

  @override
  String get tourNeedsBody =>
      'Clients who still need a plan or a session time show up here, with a button to fix it. The card disappears when nothing is left.';

  @override
  String get dayPlanComing => 'Your plan is on its way';

  @override
  String get discardSession => 'Discard';

  @override
  String get discardTitle => 'Discard this session?';

  @override
  String get discardBody =>
      'It is deleted and today is not recorded. This can\'t be undone.';

  @override
  String get discardFailed => 'Couldn\'t discard. Check your connection.';

  @override
  String get invitePackageHint =>
      'Sessions the client paid for. Each finished session takes one off.';

  @override
  String get noPackage => 'No package';

  @override
  String alreadySaved(String name) {
    return 'Already saved in My workouts as \"$name\"';
  }

  @override
  String get authPointPlan => 'Your full plan on your phone';

  @override
  String get authPointLive => 'Every set shows up live for your coach';

  @override
  String get authPointAi => 'A weekly AI summary of your progress';

  @override
  String get addTimeTitle => 'Add a time?';

  @override
  String get addTimeBody =>
      'You can set a time, or just the day. Clients can still come and start any time.';

  @override
  String get dayOnly => 'Day only';

  @override
  String get pickTime => 'Pick a time';

  @override
  String get dayTrainTodayNoTime => 'Training today';

  @override
  String get nudgeCardTitle => 'Checking in 👋';

  @override
  String nudgeCardBody(int days) {
    return 'No workout for $days days. Everything OK? Reply here.';
  }

  @override
  String get nudgeCardNoWorkout => 'No workout yet. Everything OK? Reply here.';

  @override
  String get nudgeSentChat => 'Check-in sent to the chat';

  @override
  String get tabResearch => 'Research';

  @override
  String get researchTitle => 'New research';

  @override
  String get researchSubtitle =>
      'The latest exercise and health studies from PubMed. Tap one to read it.';

  @override
  String get researchLoadFailed =>
      'Couldn\'t load the studies. Check your connection.';

  @override
  String get researchEmpty => 'No studies found right now.';
}
