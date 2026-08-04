import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Who Wants to Be a Millionaire'**
  String get appTitle;

  /// No description provided for @playNow.
  ///
  /// In en, this message translates to:
  /// **'PLAY NOW'**
  String get playNow;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'SETTINGS'**
  String get settings;

  /// No description provided for @groupInfo.
  ///
  /// In en, this message translates to:
  /// **'GROUP INFO'**
  String get groupInfo;

  /// No description provided for @leaderboard.
  ///
  /// In en, this message translates to:
  /// **'LEADERBOARD'**
  String get leaderboard;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'START GAME'**
  String get startGame;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @vietnamese.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get vietnamese;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get home;

  /// No description provided for @saveScore.
  ///
  /// In en, this message translates to:
  /// **'SAVE SCORE'**
  String get saveScore;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name...'**
  String get enterName;

  /// No description provided for @savedScore.
  ///
  /// In en, this message translates to:
  /// **'Score saved!'**
  String get savedScore;

  /// No description provided for @congratulations.
  ///
  /// In en, this message translates to:
  /// **'CONGRATULATIONS!'**
  String get congratulations;

  /// No description provided for @gameOver.
  ///
  /// In en, this message translates to:
  /// **'GAME OVER!'**
  String get gameOver;

  /// No description provided for @youWon.
  ///
  /// In en, this message translates to:
  /// **'You have won:'**
  String get youWon;

  /// No description provided for @questionLabel.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get questionLabel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @clearLeaderboardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear leaderboard?'**
  String get clearLeaderboardConfirm;

  /// No description provided for @clearLeaderboardWarning.
  ///
  /// In en, this message translates to:
  /// **'All scores will be deleted!'**
  String get clearLeaderboardWarning;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @noScores.
  ///
  /// In en, this message translates to:
  /// **'No scores saved yet.'**
  String get noScores;

  /// No description provided for @prize.
  ///
  /// In en, this message translates to:
  /// **'Prize'**
  String get prize;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @questionReached.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get questionReached;

  /// No description provided for @walkAway.
  ///
  /// In en, this message translates to:
  /// **'Walk away'**
  String get walkAway;

  /// No description provided for @walkAwayConfirm.
  ///
  /// In en, this message translates to:
  /// **'You will take {prize}.'**
  String walkAwayConfirm(Object prize);

  /// No description provided for @agree.
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get agree;

  /// No description provided for @callFriend.
  ///
  /// In en, this message translates to:
  /// **'Call a friend'**
  String get callFriend;

  /// No description provided for @callFriendHint.
  ///
  /// In en, this message translates to:
  /// **'I think the correct answer is {answerLabel}, but I am not 100% sure!'**
  String callFriendHint(Object answerLabel);

  /// No description provided for @audience.
  ///
  /// In en, this message translates to:
  /// **'Audience'**
  String get audience;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @fiftyFifty.
  ///
  /// In en, this message translates to:
  /// **'50:50'**
  String get fiftyFifty;

  /// No description provided for @groupProjectInfo.
  ///
  /// In en, this message translates to:
  /// **'Group project information'**
  String get groupProjectInfo;

  /// No description provided for @courseName.
  ///
  /// In en, this message translates to:
  /// **'Course name'**
  String get courseName;

  /// No description provided for @courseValue.
  ///
  /// In en, this message translates to:
  /// **'Mobile Device Programming'**
  String get courseValue;

  /// No description provided for @topic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get topic;

  /// No description provided for @topicValue.
  ///
  /// In en, this message translates to:
  /// **'Who Wants to Be a Millionaire Game'**
  String get topicValue;

  /// No description provided for @instructor.
  ///
  /// In en, this message translates to:
  /// **'Instructor'**
  String get instructor;

  /// No description provided for @instructorValue.
  ///
  /// In en, this message translates to:
  /// **'MSc Nguyen Xuan Que'**
  String get instructorValue;

  /// No description provided for @classCode.
  ///
  /// In en, this message translates to:
  /// **'Class code'**
  String get classCode;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @githubRepo.
  ///
  /// In en, this message translates to:
  /// **'GitHub repository'**
  String get githubRepo;

  /// No description provided for @unableToOpenRepo.
  ///
  /// In en, this message translates to:
  /// **'Unable to open GitHub repository.'**
  String get unableToOpenRepo;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @soundOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get soundOn;

  /// No description provided for @soundMuted.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get soundMuted;

  /// No description provided for @soundEnabled.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get soundEnabled;

  /// No description provided for @group13Footer.
  ///
  /// In en, this message translates to:
  /// **'Group 13 · LTTBDD'**
  String get group13Footer;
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
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
