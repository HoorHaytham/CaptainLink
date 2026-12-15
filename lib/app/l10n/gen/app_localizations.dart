import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @loadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this'**
  String get loadErrorTitle;

  /// No description provided for @loadErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get loadErrorBody;

  /// No description provided for @proFeature.
  ///
  /// In en, this message translates to:
  /// **'Pro feature. Switch plans in Profile → Subscription.'**
  String get proFeature;

  /// No description provided for @packageTitle.
  ///
  /// In en, this message translates to:
  /// **'Session package'**
  String get packageTitle;

  /// No description provided for @packageNew.
  ///
  /// In en, this message translates to:
  /// **'New package'**
  String get packageNew;

  /// No description provided for @packageSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions in the package'**
  String get packageSessions;

  /// No description provided for @packageUsedUp.
  ///
  /// In en, this message translates to:
  /// **'All sessions used. Start a new package?'**
  String get packageUsedUp;

  /// No description provided for @assessmentNew.
  ///
  /// In en, this message translates to:
  /// **'New assessment'**
  String get assessmentNew;

  /// No description provided for @assessmentEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit assessment'**
  String get assessmentEdit;

  /// No description provided for @assessmentNone.
  ///
  /// In en, this message translates to:
  /// **'No assessments yet'**
  String get assessmentNone;

  /// No description provided for @assessmentDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get assessmentDate;

  /// No description provided for @metricWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get metricWeight;

  /// No description provided for @metricBodyFat.
  ///
  /// In en, this message translates to:
  /// **'Body fat'**
  String get metricBodyFat;

  /// No description provided for @metricMuscle.
  ///
  /// In en, this message translates to:
  /// **'Muscle mass'**
  String get metricMuscle;

  /// No description provided for @metricWaist.
  ///
  /// In en, this message translates to:
  /// **'Waist'**
  String get metricWaist;

  /// No description provided for @metricHips.
  ///
  /// In en, this message translates to:
  /// **'Hips'**
  String get metricHips;

  /// No description provided for @metricChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get metricChest;

  /// No description provided for @metricArm.
  ///
  /// In en, this message translates to:
  /// **'Arm'**
  String get metricArm;

  /// No description provided for @metricThigh.
  ///
  /// In en, this message translates to:
  /// **'Thigh'**
  String get metricThigh;

  /// No description provided for @assessmentTemplate.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get assessmentTemplate;

  /// No description provided for @assessmentCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom results'**
  String get assessmentCustom;

  /// No description provided for @assessmentAddCustom.
  ///
  /// In en, this message translates to:
  /// **'Add a result'**
  String get assessmentAddCustom;

  /// No description provided for @resultValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get resultValue;

  /// No description provided for @resultUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get resultUnit;

  /// No description provided for @assessmentFile.
  ///
  /// In en, this message translates to:
  /// **'Report file (PDF or image)'**
  String get assessmentFile;

  /// No description provided for @assessmentAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach file'**
  String get assessmentAttach;

  /// No description provided for @assessmentOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Open report'**
  String get assessmentOpenFile;

  /// No description provided for @assessmentPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get assessmentPhotos;

  /// No description provided for @assessmentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this assessment?'**
  String get assessmentDeleteTitle;

  /// No description provided for @assessmentDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Its results, report and photos are removed for you and your client.'**
  String get assessmentDeleteBody;

  /// No description provided for @assessmentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add at least one result or a file.'**
  String get assessmentEmpty;

  /// No description provided for @assessmentFromFile.
  ///
  /// In en, this message translates to:
  /// **'From file'**
  String get assessmentFromFile;

  /// No description provided for @vsLast.
  ///
  /// In en, this message translates to:
  /// **'vs last'**
  String get vsLast;

  /// No description provided for @fileTooBig.
  ///
  /// In en, this message translates to:
  /// **'That file is too big (max 10 MB).'**
  String get fileTooBig;

  /// No description provided for @couldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the file.'**
  String get couldNotOpen;

  /// No description provided for @clientSettings.
  ///
  /// In en, this message translates to:
  /// **'Client settings'**
  String get clientSettings;

  /// No description provided for @pauseClient.
  ///
  /// In en, this message translates to:
  /// **'Pause client'**
  String get pauseClient;

  /// No description provided for @resumeClient.
  ///
  /// In en, this message translates to:
  /// **'Resume client'**
  String get resumeClient;

  /// No description provided for @pauseExplain.
  ///
  /// In en, this message translates to:
  /// **'Paused clients keep their plan and history, read-only, and free a seat on your plan.'**
  String get pauseExplain;

  /// No description provided for @pausedBanner.
  ///
  /// In en, this message translates to:
  /// **'Paused: read-only for now. Your coach can resume it.'**
  String get pausedBanner;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscription;

  /// No description provided for @subscriptionNote.
  ///
  /// In en, this message translates to:
  /// **'Course version: no real payments, switching is free.'**
  String get subscriptionNote;

  /// No description provided for @tierClients.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} active clients'**
  String tierClients(int max);

  /// No description provided for @tierNoLimit.
  ///
  /// In en, this message translates to:
  /// **'No client limit'**
  String get tierNoLimit;

  /// No description provided for @tierFeaturesFree.
  ///
  /// In en, this message translates to:
  /// **'Plans, logging, chat, exercise library'**
  String get tierFeaturesFree;

  /// No description provided for @tierFeaturesPaid.
  ///
  /// In en, this message translates to:
  /// **'Everything in Free + AI summaries, assessments, session packages'**
  String get tierFeaturesPaid;

  /// No description provided for @tierCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get tierCurrent;

  /// No description provided for @tierSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch to {tier}'**
  String tierSwitch(String tier);

  /// No description provided for @tierChanged.
  ///
  /// In en, this message translates to:
  /// **'You\'re on {tier} now.'**
  String tierChanged(String tier);

  /// No description provided for @downgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose who stays active'**
  String get downgradeTitle;

  /// No description provided for @downgradeBody.
  ///
  /// In en, this message translates to:
  /// **'{tier} allows {max} active clients. The others are paused: they keep their plan and history, read-only.'**
  String downgradeBody(String tier, int max);

  /// No description provided for @downgradeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Pause {count} and switch'**
  String downgradeConfirm(int count);

  /// No description provided for @aiSummary.
  ///
  /// In en, this message translates to:
  /// **'AI weekly summary'**
  String get aiSummary;

  /// No description provided for @aiProOnly.
  ///
  /// In en, this message translates to:
  /// **'Pro feature: Gemini reads this client\'s week and tells you what to focus on.'**
  String get aiProOnly;

  /// No description provided for @aiWrite.
  ///
  /// In en, this message translates to:
  /// **'Write this week\'s summary'**
  String get aiWrite;

  /// No description provided for @aiRewrite.
  ///
  /// In en, this message translates to:
  /// **'Write again'**
  String get aiRewrite;

  /// No description provided for @aiWriting.
  ///
  /// In en, this message translates to:
  /// **'Gemini is writing…'**
  String get aiWriting;

  /// No description provided for @aiWins.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get aiWins;

  /// No description provided for @aiStalled.
  ///
  /// In en, this message translates to:
  /// **'Stalled'**
  String get aiStalled;

  /// No description provided for @aiFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus next week'**
  String get aiFocus;

  /// No description provided for @aiFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t write the summary. Try again.'**
  String get aiFailed;

  /// No description provided for @aiBusy.
  ///
  /// In en, this message translates to:
  /// **'The AI is busy. Try again in a minute.'**
  String get aiBusy;

  /// No description provided for @aiPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Only numbers and exercise names are sent to the AI, never names.'**
  String get aiPrivacy;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @nudge.
  ///
  /// In en, this message translates to:
  /// **'Nudge'**
  String get nudge;

  /// No description provided for @nudgeSent.
  ///
  /// In en, this message translates to:
  /// **'Nudge sent'**
  String get nudgeSent;

  /// No description provided for @sendTestPush.
  ///
  /// In en, this message translates to:
  /// **'Send me a test notification'**
  String get sendTestPush;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'CaptainLink'**
  String get appTitle;

  /// No description provided for @tabClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get tabClients;

  /// No description provided for @tabLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get tabLibrary;

  /// No description provided for @tabChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get tabChat;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get tabPlan;

  /// No description provided for @tabProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get tabProgress;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Your coach, your plan, live.'**
  String get welcome;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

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

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Placeholder text on screens not built yet
  ///
  /// In en, this message translates to:
  /// **'Coming in step {step}'**
  String comingSoon(int step);

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log in'**
  String get haveAccount;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createAccount;

  /// No description provided for @iAmA.
  ///
  /// In en, this message translates to:
  /// **'I am a'**
  String get iAmA;

  /// No description provided for @roleCoach.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get roleCoach;

  /// No description provided for @roleClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get roleClient;

  /// No description provided for @errNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get errNameEmpty;

  /// No description provided for @errEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get errEmailInvalid;

  /// No description provided for @errPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get errPasswordShort;

  /// No description provided for @enterEmailFirst.
  ///
  /// In en, this message translates to:
  /// **'Type your email above first'**
  String get enterEmailFirst;

  /// No description provided for @resetSent.
  ///
  /// In en, this message translates to:
  /// **'Reset link sent to {email}'**
  String resetSent(String email);

  /// No description provided for @authErrEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists'**
  String get authErrEmailInUse;

  /// No description provided for @authErrWrongLogin.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password'**
  String get authErrWrongLogin;

  /// No description provided for @authErrWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak'**
  String get authErrWeakPassword;

  /// No description provided for @authErrNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get authErrNetwork;

  /// No description provided for @authErrTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a minute and try again'**
  String get authErrTooMany;

  /// No description provided for @authErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again'**
  String get authErrGeneric;

  /// No description provided for @editName.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get editName;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @loadingAccount.
  ///
  /// In en, this message translates to:
  /// **'Loading your account…'**
  String get loadingAccount;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo (optional)'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @photoUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t upload the photo. Try again'**
  String get photoUploadFailed;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @addClient.
  ///
  /// In en, this message translates to:
  /// **'Add client'**
  String get addClient;

  /// No description provided for @clientType.
  ///
  /// In en, this message translates to:
  /// **'Client type'**
  String get clientType;

  /// No description provided for @typeInGym.
  ///
  /// In en, this message translates to:
  /// **'In-gym'**
  String get typeInGym;

  /// No description provided for @typeRemote.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get typeRemote;

  /// No description provided for @typeInGymHint.
  ///
  /// In en, this message translates to:
  /// **'You run the sessions. They don\'t see the plan.'**
  String get typeInGymHint;

  /// No description provided for @typeRemoteHint.
  ///
  /// In en, this message translates to:
  /// **'They get the full plan and log workouts alone.'**
  String get typeRemoteHint;

  /// No description provided for @weeklyTarget.
  ///
  /// In en, this message translates to:
  /// **'Sessions per week'**
  String get weeklyTarget;

  /// No description provided for @weekStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Week starts on'**
  String get weekStartsOn;

  /// No description provided for @inviteHow.
  ///
  /// In en, this message translates to:
  /// **'How to invite'**
  String get inviteHow;

  /// No description provided for @inviteByQr.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get inviteByQr;

  /// No description provided for @inviteByEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get inviteByEmail;

  /// No description provided for @clientEmail.
  ///
  /// In en, this message translates to:
  /// **'Client\'s email'**
  String get clientEmail;

  /// No description provided for @createInvite.
  ///
  /// In en, this message translates to:
  /// **'Create invite'**
  String get createInvite;

  /// No description provided for @inviteSentTo.
  ///
  /// In en, this message translates to:
  /// **'Invite sent to {email}. They\'ll see it when they log in.'**
  String inviteSentTo(String email);

  /// No description provided for @scanToJoin.
  ///
  /// In en, this message translates to:
  /// **'Ask your client to scan this in CaptainLink'**
  String get scanToJoin;

  /// No description provided for @pendingInvites.
  ///
  /// In en, this message translates to:
  /// **'Pending invites'**
  String get pendingInvites;

  /// No description provided for @qrInvite.
  ///
  /// In en, this message translates to:
  /// **'QR invite'**
  String get qrInvite;

  /// No description provided for @cancelInvite.
  ///
  /// In en, this message translates to:
  /// **'Cancel invite'**
  String get cancelInvite;

  /// No description provided for @clientCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} clients · {tier}'**
  String clientCount(int count, int max, String tier);

  /// No description provided for @clientCountUnlimited.
  ///
  /// In en, this message translates to:
  /// **'{count} clients · {tier}'**
  String clientCountUnlimited(int count, String tier);

  /// No description provided for @limitReachedTitle.
  ///
  /// In en, this message translates to:
  /// **'Client limit reached'**
  String get limitReachedTitle;

  /// No description provided for @limitReachedBody.
  ///
  /// In en, this message translates to:
  /// **'Your {tier} plan allows {max} active clients. Pause a client or upgrade to add more.'**
  String limitReachedBody(String tier, int max);

  /// No description provided for @noClientsYet.
  ///
  /// In en, this message translates to:
  /// **'No clients yet. Tap \"Add client\" to invite your first one.'**
  String get noClientsYet;

  /// No description provided for @noClientsInFilter.
  ///
  /// In en, this message translates to:
  /// **'No clients here.'**
  String get noClientsInFilter;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterBehind.
  ///
  /// In en, this message translates to:
  /// **'Behind'**
  String get filterBehind;

  /// No description provided for @noSessionSet.
  ///
  /// In en, this message translates to:
  /// **'No session set'**
  String get noSessionSet;

  /// No description provided for @nextSession.
  ///
  /// In en, this message translates to:
  /// **'Next: {when}'**
  String nextSession(String when);

  /// No description provided for @lastWorkout.
  ///
  /// In en, this message translates to:
  /// **'Last workout: {when}'**
  String lastWorkout(String when);

  /// No description provided for @noWorkoutsYet.
  ///
  /// In en, this message translates to:
  /// **'No workouts yet'**
  String get noWorkoutsYet;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{today} =1{yesterday} other{{n} days ago}}'**
  String daysAgo(int n);

  /// No description provided for @tabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabOverview;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @tabAssessments.
  ///
  /// In en, this message translates to:
  /// **'Assessments'**
  String get tabAssessments;

  /// No description provided for @tabPackage.
  ///
  /// In en, this message translates to:
  /// **'Session pack'**
  String get tabPackage;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @noPlanYet.
  ///
  /// In en, this message translates to:
  /// **'No plan yet'**
  String get noPlanYet;

  /// No description provided for @edited.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get edited;

  /// No description provided for @setsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 set} other{{n} sets}}'**
  String setsCount(int n);

  /// No description provided for @noPackageYet.
  ///
  /// In en, this message translates to:
  /// **'No package yet'**
  String get noPackageYet;

  /// No description provided for @packageLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} of {total} sessions left'**
  String packageLeft(int left, int total);

  /// No description provided for @invitesForYou.
  ///
  /// In en, this message translates to:
  /// **'Invites for you'**
  String get invitesForYou;

  /// No description provided for @inviteFrom.
  ///
  /// In en, this message translates to:
  /// **'{coach} invited you'**
  String inviteFrom(String coach);

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @scanCoachQr.
  ///
  /// In en, this message translates to:
  /// **'Scan your coach\'s QR'**
  String get scanCoachQr;

  /// No description provided for @pointCamera.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at your coach\'s QR code'**
  String get pointCamera;

  /// No description provided for @joinCoachTitle.
  ///
  /// In en, this message translates to:
  /// **'Join {coach}?'**
  String joinCoachTitle(String coach);

  /// No description provided for @joined.
  ///
  /// In en, this message translates to:
  /// **'You\'re now linked with {coach}'**
  String joined(String coach);

  /// No description provided for @joinFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t join. The invite may be used already, or your coach is full.'**
  String get joinFailed;

  /// No description provided for @notAnInvite.
  ///
  /// In en, this message translates to:
  /// **'That QR code isn\'t a CaptainLink invite'**
  String get notAnInvite;

  /// No description provided for @inviteGone.
  ///
  /// In en, this message translates to:
  /// **'This invite was used or cancelled'**
  String get inviteGone;

  /// No description provided for @myCoach.
  ///
  /// In en, this message translates to:
  /// **'Your coach'**
  String get myCoach;

  /// No description provided for @libraryBrowse.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryBrowse;

  /// No description provided for @searchExercises.
  ///
  /// In en, this message translates to:
  /// **'Search exercises'**
  String get searchExercises;

  /// No description provided for @libraryOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline: showing saved exercises'**
  String get libraryOffline;

  /// No description provided for @libraryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load exercises. Check your connection.'**
  String get libraryLoadFailed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noExercisesFound.
  ///
  /// In en, this message translates to:
  /// **'No exercises found'**
  String get noExercisesFound;

  /// No description provided for @newExercise.
  ///
  /// In en, this message translates to:
  /// **'New exercise'**
  String get newExercise;

  /// No description provided for @exerciseName.
  ///
  /// In en, this message translates to:
  /// **'Exercise name'**
  String get exerciseName;

  /// No description provided for @bodyPart.
  ///
  /// In en, this message translates to:
  /// **'Body part'**
  String get bodyPart;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @deleteExerciseTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteExerciseTitle(String name);

  /// No description provided for @deleteExerciseBody.
  ///
  /// In en, this message translates to:
  /// **'Plans that already use it keep their copy.'**
  String get deleteExerciseBody;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @targetMuscles.
  ///
  /// In en, this message translates to:
  /// **'Target muscles'**
  String get targetMuscles;

  /// No description provided for @equipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get equipment;

  /// No description provided for @howToDoIt.
  ///
  /// In en, this message translates to:
  /// **'How to do it'**
  String get howToDoIt;

  /// No description provided for @customTag.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customTag;

  /// No description provided for @nameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Max 60 characters'**
  String get nameTooLong;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @buildPlan.
  ///
  /// In en, this message translates to:
  /// **'Build a plan'**
  String get buildPlan;

  /// No description provided for @newPlan.
  ///
  /// In en, this message translates to:
  /// **'New plan'**
  String get newPlan;

  /// No description provided for @addDay.
  ///
  /// In en, this message translates to:
  /// **'Add day'**
  String get addDay;

  /// No description provided for @dayName.
  ///
  /// In en, this message translates to:
  /// **'Day name'**
  String get dayName;

  /// No description provided for @renameDay.
  ///
  /// In en, this message translates to:
  /// **'Rename day'**
  String get renameDay;

  /// No description provided for @dayNumber.
  ///
  /// In en, this message translates to:
  /// **'Day {n}'**
  String dayNumber(int n);

  /// No description provided for @deleteDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteDayTitle(String name);

  /// No description provided for @deleteDayBody.
  ///
  /// In en, this message translates to:
  /// **'Its exercises leave the plan. Past sessions stay in history.'**
  String get deleteDayBody;

  /// No description provided for @longPressDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press a day to add or delete days'**
  String get longPressDaysHint;

  /// No description provided for @noDaysYet.
  ///
  /// In en, this message translates to:
  /// **'No training days yet. Add the first one.'**
  String get noDaysYet;

  /// No description provided for @noExercisesInDay.
  ///
  /// In en, this message translates to:
  /// **'No exercises yet. Tap \"Add exercise\".'**
  String get noExercisesInDay;

  /// No description provided for @addExercise.
  ///
  /// In en, this message translates to:
  /// **'Add exercise'**
  String get addExercise;

  /// No description provided for @addToDay.
  ///
  /// In en, this message translates to:
  /// **'Add to day'**
  String get addToDay;

  /// No description provided for @exercisesCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No exercises} =1{1 exercise} other{{n} exercises}}'**
  String exercisesCount(int n);

  /// No description provided for @sets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get sets;

  /// No description provided for @reps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get reps;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @rest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get rest;

  /// No description provided for @weightKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get weightKg;

  /// No description provided for @repFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get repFrom;

  /// No description provided for @repTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get repTo;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get seconds;

  /// No description provided for @typeRepRange.
  ///
  /// In en, this message translates to:
  /// **'Rep range'**
  String get typeRepRange;

  /// No description provided for @typeFixedReps.
  ///
  /// In en, this message translates to:
  /// **'Fixed reps'**
  String get typeFixedReps;

  /// No description provided for @typeTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get typeTime;

  /// No description provided for @repRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Only rep-range exercises can level up (suggest a heavier weight).'**
  String get repRangeHint;

  /// No description provided for @bestsHint.
  ///
  /// In en, this message translates to:
  /// **'This type tracks personal bests instead of level ups.'**
  String get bestsHint;

  /// No description provided for @supersetWithNext.
  ///
  /// In en, this message translates to:
  /// **'Superset with next'**
  String get supersetWithNext;

  /// No description provided for @superset.
  ///
  /// In en, this message translates to:
  /// **'Superset'**
  String get superset;

  /// No description provided for @exerciseDetails.
  ///
  /// In en, this message translates to:
  /// **'Exercise details'**
  String get exerciseDetails;

  /// No description provided for @youtubeLink.
  ///
  /// In en, this message translates to:
  /// **'YouTube link (optional)'**
  String get youtubeLink;

  /// No description provided for @notYoutube.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t a YouTube link'**
  String get notYoutube;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @noWeight.
  ///
  /// In en, this message translates to:
  /// **'No weight'**
  String get noWeight;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Check your connection and try again.'**
  String get saveFailed;

  /// No description provided for @unsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get unsavedTitle;

  /// No description provided for @unsavedBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes to this plan will be lost.'**
  String get unsavedBody;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @startSession.
  ///
  /// In en, this message translates to:
  /// **'Start session'**
  String get startSession;

  /// No description provided for @resumeSession.
  ///
  /// In en, this message translates to:
  /// **'Resume session'**
  String get resumeSession;

  /// No description provided for @otherDay.
  ///
  /// In en, this message translates to:
  /// **'Other day'**
  String get otherDay;

  /// No description provided for @pickDay.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get pickDay;

  /// No description provided for @nextUpDay.
  ///
  /// In en, this message translates to:
  /// **'Next: {day}'**
  String nextUpDay(String day);

  /// No description provided for @liveSession.
  ///
  /// In en, this message translates to:
  /// **'Live now: {day}'**
  String liveSession(String day);

  /// No description provided for @watch.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get watch;

  /// No description provided for @finishSession.
  ///
  /// In en, this message translates to:
  /// **'Finish session'**
  String get finishSession;

  /// No description provided for @finishTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish this session?'**
  String get finishTitle;

  /// No description provided for @finishBody.
  ///
  /// In en, this message translates to:
  /// **'Today ticks on the week calendar for both of you.'**
  String get finishBody;

  /// No description provided for @finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// No description provided for @colSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get colSet;

  /// No description provided for @colKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get colKg;

  /// No description provided for @colReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get colReps;

  /// No description provided for @colTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get colTime;

  /// No description provided for @restLabel.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get restLabel;

  /// No description provided for @plus15.
  ///
  /// In en, this message translates to:
  /// **'+15 s'**
  String get plus15;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @levelUp.
  ///
  /// In en, this message translates to:
  /// **'Level up'**
  String get levelUp;

  /// No description provided for @goHeavier.
  ///
  /// In en, this message translates to:
  /// **'Hit the top last time: go heavier'**
  String get goHeavier;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @upNext.
  ///
  /// In en, this message translates to:
  /// **'Up next: {name} · set {n}'**
  String upNext(String name, int n);

  /// No description provided for @allSetsDone.
  ///
  /// In en, this message translates to:
  /// **'All sets done. Tap Finish when you\'re ready.'**
  String get allSetsDone;

  /// No description provided for @noSetsYet.
  ///
  /// In en, this message translates to:
  /// **'No sets yet. They appear here as they\'re logged.'**
  String get noSetsYet;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get inProgress;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Locked: more than 24 h ago'**
  String get locked;

  /// No description provided for @editingFinished.
  ///
  /// In en, this message translates to:
  /// **'Editing a finished session. Changes are marked \"Edited\".'**
  String get editingFinished;

  /// No description provided for @startFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start. Check your connection.'**
  String get startFailed;

  /// No description provided for @todayWorkout.
  ///
  /// In en, this message translates to:
  /// **'Today\'s workout'**
  String get todayWorkout;

  /// No description provided for @statSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get statSessions;

  /// No description provided for @levelUps.
  ///
  /// In en, this message translates to:
  /// **'Level ups'**
  String get levelUps;

  /// No description provided for @statStreak.
  ///
  /// In en, this message translates to:
  /// **'Week streak'**
  String get statStreak;

  /// No description provided for @recentSessions.
  ///
  /// In en, this message translates to:
  /// **'Recent sessions'**
  String get recentSessions;

  /// No description provided for @yourPlan.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get yourPlan;

  /// No description provided for @inGymPlanNote.
  ///
  /// In en, this message translates to:
  /// **'Your coach keeps your plan. Every session you do together shows here.'**
  String get inGymPlanNote;

  /// No description provided for @noSessionsYet.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet.'**
  String get noSessionsYet;

  /// No description provided for @noCoachYet.
  ///
  /// In en, this message translates to:
  /// **'Join a coach first: scan their QR on Home.'**
  String get noCoachYet;

  /// No description provided for @personalBests.
  ///
  /// In en, this message translates to:
  /// **'Personal bests'**
  String get personalBests;

  /// No description provided for @trends.
  ///
  /// In en, this message translates to:
  /// **'Trends'**
  String get trends;

  /// No description provided for @levelUpCardEmpty.
  ///
  /// In en, this message translates to:
  /// **'Hit the top of a rep range and you level up: time for a heavier weight.'**
  String get levelUpCardEmpty;

  /// No description provided for @levelUpCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 level up} other{{n} level ups}}'**
  String levelUpCount(int n);

  /// No description provided for @noProgressYet.
  ///
  /// In en, this message translates to:
  /// **'Finish a few sessions and your progress shows here.'**
  String get noProgressYet;

  /// No description provided for @progressPhotos.
  ///
  /// In en, this message translates to:
  /// **'Progress photos'**
  String get progressPhotos;

  /// No description provided for @photosPrivateNote.
  ///
  /// In en, this message translates to:
  /// **'Private: only you see these until you send one to your coach.'**
  String get photosPrivateNote;

  /// No description provided for @sendToCoach.
  ///
  /// In en, this message translates to:
  /// **'Send to coach'**
  String get sendToCoach;

  /// No description provided for @unsend.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get unsend;

  /// No description provided for @sentToCoach.
  ///
  /// In en, this message translates to:
  /// **'Sent to coach'**
  String get sentToCoach;

  /// No description provided for @deletePhoto.
  ///
  /// In en, this message translates to:
  /// **'Delete photo'**
  String get deletePhoto;

  /// No description provided for @deletePhotoBody.
  ///
  /// In en, this message translates to:
  /// **'This photo is deleted for good, also from your coach\'s view.'**
  String get deletePhotoBody;

  /// No description provided for @addProgressPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addProgressPhoto;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get typeMessage;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @voiceNote.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get voiceNote;

  /// No description provided for @recording.
  ///
  /// In en, this message translates to:
  /// **'Recording… {time}'**
  String recording(String time);

  /// No description provided for @micDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone to send voice notes.'**
  String get micDenied;

  /// No description provided for @sendPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get sendPhoto;

  /// No description provided for @setSessionTime.
  ///
  /// In en, this message translates to:
  /// **'Set session time'**
  String get setSessionTime;

  /// No description provided for @sendWorkoutDay.
  ///
  /// In en, this message translates to:
  /// **'Send workout day'**
  String get sendWorkoutDay;

  /// No description provided for @sessionCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Next session'**
  String get sessionCardTitle;

  /// No description provided for @confirmSession.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmSession;

  /// No description provided for @sessionConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get sessionConfirmed;

  /// No description provided for @waitingForClient.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your client to confirm'**
  String get waitingForClient;

  /// No description provided for @deleteForBoth.
  ///
  /// In en, this message translates to:
  /// **'Delete for both of you?'**
  String get deleteForBoth;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Say hi!'**
  String get noMessagesYet;

  /// No description provided for @chatReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This link is paused: chat is read-only.'**
  String get chatReadOnly;

  /// No description provided for @sendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send. Check your connection.'**
  String get sendFailed;

  /// No description provided for @workoutDayCard.
  ///
  /// In en, this message translates to:
  /// **'Workout: {day}'**
  String workoutDayCard(String day);

  /// No description provided for @sessionDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Session finished'**
  String get sessionDoneTitle;

  /// No description provided for @minutesCount.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minutesCount(int n);

  /// No description provided for @logASetFirst.
  ///
  /// In en, this message translates to:
  /// **'Log at least one set to finish.'**
  String get logASetFirst;

  /// No description provided for @doneToday.
  ///
  /// In en, this message translates to:
  /// **'Done today: {day}'**
  String doneToday(String day);

  /// No description provided for @startAnother.
  ///
  /// In en, this message translates to:
  /// **'Start another'**
  String get startAnother;

  /// No description provided for @startAnotherTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a second session today?'**
  String get startAnotherTitle;

  /// No description provided for @startAnotherBody.
  ///
  /// In en, this message translates to:
  /// **'A session was already finished today. A new one counts as another session.'**
  String get startAnotherBody;

  /// No description provided for @letsGo.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go, {name}!'**
  String letsGo(String name);

  /// No description provided for @dayTrainToday.
  ///
  /// In en, this message translates to:
  /// **'Training today at {time}'**
  String dayTrainToday(String time);

  /// No description provided for @dayWorkoutReady.
  ///
  /// In en, this message translates to:
  /// **'Today\'s workout is ready'**
  String get dayWorkoutReady;

  /// No description provided for @dayDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Great work today 💪'**
  String get dayDoneToday;

  /// No description provided for @dayWeekDone.
  ///
  /// In en, this message translates to:
  /// **'Week goal reached. Well done!'**
  String get dayWeekDone;

  /// No description provided for @dayRest.
  ///
  /// In en, this message translates to:
  /// **'Rest day. Recover well.'**
  String get dayRest;

  /// No description provided for @weekTargetLine.
  ///
  /// In en, this message translates to:
  /// **'{n} per week · starts {day}'**
  String weekTargetLine(int n, String day);

  /// No description provided for @newSet.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newSet;

  /// No description provided for @lastShort.
  ///
  /// In en, this message translates to:
  /// **'Last: {value}'**
  String lastShort(String value);

  /// No description provided for @setsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} sets done'**
  String setsProgress(int done, int total);

  /// No description provided for @upNextTitle.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get upNextTitle;

  /// No description provided for @setXofY.
  ///
  /// In en, this message translates to:
  /// **'Set {n} of {of}'**
  String setXofY(int n, int of);

  /// No description provided for @levelUpMoment.
  ///
  /// In en, this message translates to:
  /// **'Level up! {name}'**
  String levelUpMoment(String name);

  /// No description provided for @restingNow.
  ///
  /// In en, this message translates to:
  /// **'Resting'**
  String get restingNow;

  /// No description provided for @planSavedShort.
  ///
  /// In en, this message translates to:
  /// **'Plan saved ✓'**
  String get planSavedShort;

  /// No description provided for @updatedToday.
  ///
  /// In en, this message translates to:
  /// **'Updated today'**
  String get updatedToday;

  /// No description provided for @updatedOn.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String updatedOn(String date);

  /// No description provided for @editDay.
  ///
  /// In en, this message translates to:
  /// **'Edit day'**
  String get editDay;

  /// No description provided for @linkSuperset.
  ///
  /// In en, this message translates to:
  /// **'Superset with next'**
  String get linkSuperset;

  /// No description provided for @unlinkSuperset.
  ///
  /// In en, this message translates to:
  /// **'Unlink superset'**
  String get unlinkSuperset;

  /// No description provided for @repRangeShort.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get repRangeShort;

  /// No description provided for @fixedShort.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get fixedShort;

  /// No description provided for @timeShort.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeShort;

  /// No description provided for @statDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get statDuration;

  /// No description provided for @statSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get statSets;

  /// No description provided for @statVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get statVolume;

  /// No description provided for @bestSetLabel.
  ///
  /// In en, this message translates to:
  /// **'Best {value}'**
  String bestSetLabel(String value);

  /// No description provided for @vsLastKg.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg vs last'**
  String vsLastKg(String kg);

  /// No description provided for @vsLastReps.
  ///
  /// In en, this message translates to:
  /// **'{n} reps vs last'**
  String vsLastReps(String n);

  /// No description provided for @vsLastSame.
  ///
  /// In en, this message translates to:
  /// **'Same as last'**
  String get vsLastSame;

  /// No description provided for @firstTime.
  ///
  /// In en, this message translates to:
  /// **'First time'**
  String get firstTime;

  /// No description provided for @coachNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get coachNote;

  /// No description provided for @progressPhotoCard.
  ///
  /// In en, this message translates to:
  /// **'📸 Progress photo · {date}'**
  String progressPhotoCard(String date);

  /// No description provided for @photoNoLongerShared.
  ///
  /// In en, this message translates to:
  /// **'Photo no longer shared'**
  String get photoNoLongerShared;

  /// No description provided for @chatMedia.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get chatMedia;

  /// No description provided for @noMediaYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get noMediaYet;

  /// No description provided for @aiFocusThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Focus for the rest of this week'**
  String get aiFocusThisWeek;

  /// No description provided for @aiCovers.
  ///
  /// In en, this message translates to:
  /// **'Week of {week} · written {when}'**
  String aiCovers(String week, String when);

  /// No description provided for @stepsEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get stepsEnglish;

  /// No description provided for @stepsHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden from the client'**
  String get stepsHidden;

  /// No description provided for @stepsShow.
  ///
  /// In en, this message translates to:
  /// **'Show \"How to do it\" to the client'**
  String get stepsShow;

  /// No description provided for @stepsYours.
  ///
  /// In en, this message translates to:
  /// **'Your steps (optional)'**
  String get stepsYours;

  /// No description provided for @stepsHint.
  ///
  /// In en, this message translates to:
  /// **'Empty = the library\'s English steps'**
  String get stepsHint;

  /// No description provided for @warmupTitle.
  ///
  /// In en, this message translates to:
  /// **'Warm-up · dynamic'**
  String get warmupTitle;

  /// No description provided for @cooldownTitle.
  ///
  /// In en, this message translates to:
  /// **'Cool-down · static'**
  String get cooldownTitle;

  /// No description provided for @warmupShort.
  ///
  /// In en, this message translates to:
  /// **'Warm-up'**
  String get warmupShort;

  /// No description provided for @cooldownShort.
  ///
  /// In en, this message translates to:
  /// **'Cool-down'**
  String get cooldownShort;

  /// No description provided for @addStretch.
  ///
  /// In en, this message translates to:
  /// **'Add stretch'**
  String get addStretch;

  /// No description provided for @useSavedSet.
  ///
  /// In en, this message translates to:
  /// **'Use a saved set'**
  String get useSavedSet;

  /// No description provided for @saveSet.
  ///
  /// In en, this message translates to:
  /// **'Save this set'**
  String get saveSet;

  /// No description provided for @saveToWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Save to my workouts'**
  String get saveToWorkouts;

  /// No description provided for @savedToWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Saved to My workouts'**
  String get savedToWorkouts;

  /// No description provided for @librarySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get librarySaved;

  /// No description provided for @savedDays.
  ///
  /// In en, this message translates to:
  /// **'Workout days'**
  String get savedDays;

  /// No description provided for @savedWarmups.
  ///
  /// In en, this message translates to:
  /// **'Warm-ups'**
  String get savedWarmups;

  /// No description provided for @savedCooldowns.
  ///
  /// In en, this message translates to:
  /// **'Cool-downs'**
  String get savedCooldowns;

  /// No description provided for @newDayTitle.
  ///
  /// In en, this message translates to:
  /// **'New day'**
  String get newDayTitle;

  /// No description provided for @blankDay.
  ///
  /// In en, this message translates to:
  /// **'Blank day'**
  String get blankDay;

  /// No description provided for @fromMyWorkouts.
  ///
  /// In en, this message translates to:
  /// **'From my workouts'**
  String get fromMyWorkouts;

  /// No description provided for @noSavedYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet. In a plan, save a day or a stretch set to reuse it for other clients.'**
  String get noSavedYet;

  /// No description provided for @noStretchesYet.
  ///
  /// In en, this message translates to:
  /// **'Optional: add stretches here.'**
  String get noStretchesYet;

  /// No description provided for @introSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get introSkip;

  /// No description provided for @introNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get introNext;

  /// No description provided for @introStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s start'**
  String get introStart;

  /// No description provided for @introCoachTitle1.
  ///
  /// In en, this message translates to:
  /// **'Welcome, Captain {name}'**
  String introCoachTitle1(String name);

  /// No description provided for @introCoachBody1.
  ///
  /// In en, this message translates to:
  /// **'CaptainLink keeps all your clients in one place: their plans, sessions and progress.'**
  String get introCoachBody1;

  /// No description provided for @introCoachTitle2.
  ///
  /// In en, this message translates to:
  /// **'Invite your clients'**
  String get introCoachTitle2;

  /// No description provided for @introCoachBody2.
  ///
  /// In en, this message translates to:
  /// **'Show a QR code in the gym, give them a short code, or invite them by email. No phone numbers needed.'**
  String get introCoachBody2;

  /// No description provided for @introCoachTitle3.
  ///
  /// In en, this message translates to:
  /// **'Build their plan'**
  String get introCoachTitle3;

  /// No description provided for @introCoachBody3.
  ///
  /// In en, this message translates to:
  /// **'Days, exercises, warm-up and cool-down. Save a day once and reuse it for any client.'**
  String get introCoachBody3;

  /// No description provided for @introCoachTitle4.
  ///
  /// In en, this message translates to:
  /// **'Log sessions live'**
  String get introCoachTitle4;

  /// No description provided for @introCoachBody4.
  ///
  /// In en, this message translates to:
  /// **'Tick each set and your client sees it on their phone as it happens, with level ups and rest time.'**
  String get introCoachBody4;

  /// No description provided for @introClientTitle1.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String introClientTitle1(String name);

  /// No description provided for @introClientBody1.
  ///
  /// In en, this message translates to:
  /// **'CaptainLink connects you with your coach: your sessions, your week and your progress, always up to date.'**
  String get introClientBody1;

  /// No description provided for @introClientTitle2.
  ///
  /// In en, this message translates to:
  /// **'Join your coach'**
  String get introClientTitle2;

  /// No description provided for @introClientBody2.
  ///
  /// In en, this message translates to:
  /// **'Scan your coach\'s QR code or type their invite code. Invites sent to your email show up on Home.'**
  String get introClientBody2;

  /// No description provided for @introClientTitle3.
  ///
  /// In en, this message translates to:
  /// **'Train together'**
  String get introClientTitle3;

  /// No description provided for @introClientBody3.
  ///
  /// In en, this message translates to:
  /// **'During a session, every set appears live on your phone. Your week ticks itself.'**
  String get introClientBody3;

  /// No description provided for @introClientTitle4.
  ///
  /// In en, this message translates to:
  /// **'Stay in touch'**
  String get introClientTitle4;

  /// No description provided for @introClientBody4.
  ///
  /// In en, this message translates to:
  /// **'Chat, voice notes and progress photos. Your photos stay private until you send them.'**
  String get introClientBody4;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @orTypeCode.
  ///
  /// In en, this message translates to:
  /// **'No app yet? They can install CaptainLink, sign up as a client and type this code:'**
  String get orTypeCode;

  /// No description provided for @inviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCode;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code {code}'**
  String codeLabel(String code);

  /// No description provided for @waitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting · {type}'**
  String waitingFor(String type);

  /// No description provided for @haveCode.
  ///
  /// In en, this message translates to:
  /// **'Have an invite code?'**
  String get haveCode;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @noInviteForCode.
  ///
  /// In en, this message translates to:
  /// **'No open invite with this code. Check it with your coach.'**
  String get noInviteForCode;

  /// No description provided for @editPhotoSteps.
  ///
  /// In en, this message translates to:
  /// **'Edit photo & steps'**
  String get editPhotoSteps;

  /// No description provided for @myPhoto.
  ///
  /// In en, this message translates to:
  /// **'My photo'**
  String get myPhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @mySteps.
  ///
  /// In en, this message translates to:
  /// **'My steps'**
  String get mySteps;

  /// No description provided for @myStepsHelp.
  ///
  /// In en, this message translates to:
  /// **'Any language. Each line is a step. Copied into plans when you add this exercise.'**
  String get myStepsHelp;

  /// No description provided for @splashQuote1.
  ///
  /// In en, this message translates to:
  /// **'One more rep than last time.'**
  String get splashQuote1;

  /// No description provided for @splashQuote2.
  ///
  /// In en, this message translates to:
  /// **'Every set counts.'**
  String get splashQuote2;

  /// No description provided for @splashQuote3.
  ///
  /// In en, this message translates to:
  /// **'Stronger than last week.'**
  String get splashQuote3;

  /// No description provided for @splashQuote4.
  ///
  /// In en, this message translates to:
  /// **'Show up. Your coach sees every rep.'**
  String get splashQuote4;

  /// No description provided for @splashQuote5.
  ///
  /// In en, this message translates to:
  /// **'Small steps, every week.'**
  String get splashQuote5;

  /// No description provided for @accountNotLoading.
  ///
  /// In en, this message translates to:
  /// **'Your account didn\'t load.'**
  String get accountNotLoading;

  /// No description provided for @removeClient.
  ///
  /// In en, this message translates to:
  /// **'Remove client'**
  String get removeClient;

  /// No description provided for @removeClientTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeClientTitle(String name);

  /// No description provided for @removeClientBody.
  ///
  /// In en, this message translates to:
  /// **'They leave your list and free a spot in your plan. Their sessions, chat and assessments stay saved, and you can invite them again later.'**
  String get removeClientBody;

  /// No description provided for @clientRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} was removed'**
  String clientRemoved(String name);

  /// No description provided for @accountGone.
  ///
  /// In en, this message translates to:
  /// **'This account doesn\'t exist any more. Log in with another one or create a new account.'**
  String get accountGone;

  /// No description provided for @accountNoProfile.
  ///
  /// In en, this message translates to:
  /// **'This account isn\'t finished: its profile is missing. Tap Create an account and sign up again with the same email and password.'**
  String get accountNoProfile;

  /// No description provided for @editExercise.
  ///
  /// In en, this message translates to:
  /// **'Edit exercise'**
  String get editExercise;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @videoTitle.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get videoTitle;

  /// No description provided for @videoLink.
  ///
  /// In en, this message translates to:
  /// **'Video link (YouTube or any link)'**
  String get videoLink;

  /// No description provided for @notALink.
  ///
  /// In en, this message translates to:
  /// **'Paste a full link that starts with https://'**
  String get notALink;

  /// No description provided for @addVideo.
  ///
  /// In en, this message translates to:
  /// **'Add a video (up to 1 min)'**
  String get addVideo;

  /// No description provided for @changeVideo.
  ///
  /// In en, this message translates to:
  /// **'Change video'**
  String get changeVideo;

  /// No description provided for @removeVideo.
  ///
  /// In en, this message translates to:
  /// **'Remove video'**
  String get removeVideo;

  /// No description provided for @recordVideo.
  ///
  /// In en, this message translates to:
  /// **'Record a video'**
  String get recordVideo;

  /// No description provided for @videoReady.
  ///
  /// In en, this message translates to:
  /// **'New video ({mb} MB), uploads when you save'**
  String videoReady(String mb);

  /// No description provided for @videoUploaded.
  ///
  /// In en, this message translates to:
  /// **'Your video'**
  String get videoUploaded;

  /// No description provided for @videoTooBig.
  ///
  /// In en, this message translates to:
  /// **'That video is over 50 MB. Pick a shorter one.'**
  String get videoTooBig;

  /// No description provided for @uploadingVideo.
  ///
  /// In en, this message translates to:
  /// **'Uploading video…'**
  String get uploadingVideo;

  /// No description provided for @bodyPartHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick one or type your own'**
  String get bodyPartHelp;

  /// No description provided for @watchVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch video'**
  String get watchVideo;

  /// No description provided for @openVideoLink.
  ///
  /// In en, this message translates to:
  /// **'Watch on YouTube'**
  String get openVideoLink;

  /// No description provided for @openLink.
  ///
  /// In en, this message translates to:
  /// **'Open video link'**
  String get openLink;

  /// No description provided for @cantOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link.'**
  String get cantOpenLink;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @tourDone.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get tourDone;

  /// No description provided for @tourCount.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String tourCount(int n, int total);

  /// No description provided for @takeTour.
  ///
  /// In en, this message translates to:
  /// **'Take the tour'**
  String get takeTour;

  /// No description provided for @tourInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite your clients'**
  String get tourInviteTitle;

  /// No description provided for @tourInviteBody.
  ///
  /// In en, this message translates to:
  /// **'Show a QR code in the gym, share a short code, or invite by email. No phone numbers needed.'**
  String get tourInviteBody;

  /// No description provided for @tourFiltersTitle.
  ///
  /// In en, this message translates to:
  /// **'Find clients fast'**
  String get tourFiltersTitle;

  /// No description provided for @tourFiltersBody.
  ///
  /// In en, this message translates to:
  /// **'Filter in-gym or remote clients, or see who is behind this week and nudge them.'**
  String get tourFiltersBody;

  /// No description provided for @tourClientPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Each client\'s page'**
  String get tourClientPageTitle;

  /// No description provided for @tourClientPageBody.
  ///
  /// In en, this message translates to:
  /// **'Tap a client to build their plan, start a live session, set the next session, and keep assessments and packages.'**
  String get tourClientPageBody;

  /// No description provided for @tourSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'1,300+ exercises'**
  String get tourSearchTitle;

  /// No description provided for @tourSearchBody.
  ///
  /// In en, this message translates to:
  /// **'Search by name or filter by body part. Your own exercises show first.'**
  String get tourSearchBody;

  /// No description provided for @tourExerciseTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get tourExerciseTitle;

  /// No description provided for @tourExerciseBody.
  ///
  /// In en, this message translates to:
  /// **'Tap an exercise to see it move. The pencil lets you add your photo, a video, a description and your own steps.'**
  String get tourExerciseBody;

  /// No description provided for @tourNewExerciseTitle.
  ///
  /// In en, this message translates to:
  /// **'Your own exercises'**
  String get tourNewExerciseTitle;

  /// No description provided for @tourNewExerciseBody.
  ///
  /// In en, this message translates to:
  /// **'Missing a move? Add it with a name in any language, a photo and a video.'**
  String get tourNewExerciseBody;

  /// No description provided for @tourSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved workouts'**
  String get tourSavedTitle;

  /// No description provided for @tourSavedBody.
  ///
  /// In en, this message translates to:
  /// **'Save a day or a warm-up once and reuse it for any client.'**
  String get tourSavedBody;

  /// No description provided for @tourChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get tourChatTitle;

  /// No description provided for @tourChatBodyCoach.
  ///
  /// In en, this message translates to:
  /// **'Message each client: photos, voice notes, session times and workout days.'**
  String get tourChatBodyCoach;

  /// No description provided for @tourResearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Research'**
  String get tourResearchTitle;

  /// No description provided for @tourResearchBody.
  ///
  /// In en, this message translates to:
  /// **'The newest exercise and health studies. Tap one to read it on PubMed; pull down to refresh.'**
  String get tourResearchBody;

  /// No description provided for @tourChatBodyClient.
  ///
  /// In en, this message translates to:
  /// **'Message your coach, send voice notes and confirm session times.'**
  String get tourChatBodyClient;

  /// No description provided for @tourSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your way'**
  String get tourSettingsTitle;

  /// No description provided for @tourSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'Switch between Arabic and English, light and dark.'**
  String get tourSettingsBody;

  /// No description provided for @tourHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your home'**
  String get tourHomeTitle;

  /// No description provided for @tourHomeBody.
  ///
  /// In en, this message translates to:
  /// **'Today\'s workout, your session time and your week\'s goal all live here.'**
  String get tourHomeBody;

  /// No description provided for @tourJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join your coach'**
  String get tourJoinTitle;

  /// No description provided for @tourJoinBody.
  ///
  /// In en, this message translates to:
  /// **'Your coach can invite your email: the invite appears right here, just tap Accept. Or scan their QR code, or type the short code they gave you.'**
  String get tourJoinBody;

  /// No description provided for @tourPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get tourPlanTitle;

  /// No description provided for @tourPlanBody.
  ///
  /// In en, this message translates to:
  /// **'Your coach\'s plan, day by day, with how to do each exercise.'**
  String get tourPlanBody;

  /// No description provided for @tourProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get tourProgressTitle;

  /// No description provided for @tourProgressBody.
  ///
  /// In en, this message translates to:
  /// **'Level ups, personal bests and private progress photos you choose to share.'**
  String get tourProgressBody;

  /// No description provided for @tierPrice.
  ///
  /// In en, this message translates to:
  /// **'{price} EGP / month'**
  String tierPrice(String price);

  /// No description provided for @needsYou.
  ///
  /// In en, this message translates to:
  /// **'Needs you'**
  String get needsYou;

  /// No description provided for @needNoPlan.
  ///
  /// In en, this message translates to:
  /// **'{name} has no plan yet'**
  String needNoPlan(String name);

  /// No description provided for @needNoTime.
  ///
  /// In en, this message translates to:
  /// **'{name} has no session time'**
  String needNoTime(String name);

  /// No description provided for @needBuild.
  ///
  /// In en, this message translates to:
  /// **'Build plan'**
  String get needBuild;

  /// No description provided for @needSetTime.
  ///
  /// In en, this message translates to:
  /// **'Set time'**
  String get needSetTime;

  /// No description provided for @joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join your coach'**
  String get joinTitle;

  /// No description provided for @joinWait.
  ///
  /// In en, this message translates to:
  /// **'Wait for an invite: when your coach invites {email}, it shows up right here.'**
  String joinWait(String email);

  /// No description provided for @joinOr.
  ///
  /// In en, this message translates to:
  /// **'Or join now:'**
  String get joinOr;

  /// No description provided for @planComing.
  ///
  /// In en, this message translates to:
  /// **'{name} is preparing your plan'**
  String planComing(String name);

  /// No description provided for @planComingBody.
  ///
  /// In en, this message translates to:
  /// **'It shows up here as soon as it\'s saved.'**
  String get planComingBody;

  /// No description provided for @tourNeedsTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs you'**
  String get tourNeedsTitle;

  /// No description provided for @tourNeedsBody.
  ///
  /// In en, this message translates to:
  /// **'Clients who still need a plan or a session time show up here, with a button to fix it. The card disappears when nothing is left.'**
  String get tourNeedsBody;

  /// No description provided for @dayPlanComing.
  ///
  /// In en, this message translates to:
  /// **'Your plan is on its way'**
  String get dayPlanComing;

  /// No description provided for @discardSession.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardSession;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this session?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In en, this message translates to:
  /// **'It is deleted and today is not recorded. This can\'t be undone.'**
  String get discardBody;

  /// No description provided for @discardFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t discard. Check your connection.'**
  String get discardFailed;

  /// No description provided for @invitePackageHint.
  ///
  /// In en, this message translates to:
  /// **'Sessions the client paid for. Each finished session takes one off.'**
  String get invitePackageHint;

  /// No description provided for @noPackage.
  ///
  /// In en, this message translates to:
  /// **'No package'**
  String get noPackage;

  /// No description provided for @alreadySaved.
  ///
  /// In en, this message translates to:
  /// **'Already saved in My workouts as \"{name}\"'**
  String alreadySaved(String name);

  /// No description provided for @authPointPlan.
  ///
  /// In en, this message translates to:
  /// **'Your full plan on your phone'**
  String get authPointPlan;

  /// No description provided for @authPointLive.
  ///
  /// In en, this message translates to:
  /// **'Every set shows up live for your coach'**
  String get authPointLive;

  /// No description provided for @authPointAi.
  ///
  /// In en, this message translates to:
  /// **'A weekly AI summary of your progress'**
  String get authPointAi;

  /// No description provided for @addTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a time?'**
  String get addTimeTitle;

  /// No description provided for @addTimeBody.
  ///
  /// In en, this message translates to:
  /// **'You can set a time, or just the day. Clients can still come and start any time.'**
  String get addTimeBody;

  /// No description provided for @dayOnly.
  ///
  /// In en, this message translates to:
  /// **'Day only'**
  String get dayOnly;

  /// No description provided for @pickTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get pickTime;

  /// No description provided for @dayTrainTodayNoTime.
  ///
  /// In en, this message translates to:
  /// **'Training today'**
  String get dayTrainTodayNoTime;

  /// No description provided for @nudgeCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Checking in 👋'**
  String get nudgeCardTitle;

  /// No description provided for @nudgeCardBody.
  ///
  /// In en, this message translates to:
  /// **'No workout for {days} days. Everything OK? Reply here.'**
  String nudgeCardBody(int days);

  /// No description provided for @nudgeCardNoWorkout.
  ///
  /// In en, this message translates to:
  /// **'No workout yet. Everything OK? Reply here.'**
  String get nudgeCardNoWorkout;

  /// No description provided for @nudgeSentChat.
  ///
  /// In en, this message translates to:
  /// **'Check-in sent to the chat'**
  String get nudgeSentChat;

  /// No description provided for @tabResearch.
  ///
  /// In en, this message translates to:
  /// **'Research'**
  String get tabResearch;

  /// No description provided for @researchTitle.
  ///
  /// In en, this message translates to:
  /// **'New research'**
  String get researchTitle;

  /// No description provided for @researchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The latest exercise and health studies from PubMed. Tap one to read it.'**
  String get researchSubtitle;

  /// No description provided for @researchLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the studies. Check your connection.'**
  String get researchLoadFailed;

  /// No description provided for @researchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No studies found right now.'**
  String get researchEmpty;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
