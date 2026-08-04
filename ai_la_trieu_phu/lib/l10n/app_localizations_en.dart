// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en'])
    : super(locale);

  @override
  String get appTitle => 'Who Wants to Be a Millionaire';

  @override
  String get playNow => 'PLAY NOW';

  @override
  String get settings => 'SETTINGS';

  @override
  String get groupInfo => 'GROUP INFO';

  @override
  String get leaderboard => 'LEADERBOARD';

  @override
  String get startGame => 'START GAME';

  @override
  String get sound => 'Sound';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get vietnamese => 'Tiếng Việt';

  @override
  String get home => 'Back to home';

  @override
  String get saveScore => 'SAVE SCORE';

  @override
  String get enterName => 'Enter your name...';

  @override
  String get savedScore => 'Score saved!';

  @override
  String get congratulations => 'CONGRATULATIONS!';

  @override
  String get gameOver => 'GAME OVER!';

  @override
  String get youWon => 'You have won:';

  @override
  String get questionLabel => 'Question';

  @override
  String get back => 'Back';

  @override
  String get clearAll => 'Clear all';

  @override
  String get clearLeaderboardConfirm =>
      'Clear leaderboard?';

  @override
  String get clearLeaderboardWarning =>
      'All scores will be deleted!';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get noScores => 'No scores saved yet.';

  @override
  String get prize => 'Prize';

  @override
  String get name => 'Name';

  @override
  String get questionReached => 'Question';

  @override
  String get walkAway => 'Walk away';

  @override
  String walkAwayConfirm(Object prize) {
    return 'You will take $prize.';
  }

  @override
  String get agree => 'Agree';

  @override
  String get callFriend => 'Call a friend';

  @override
  String callFriendHint(Object answerLabel) {
    return 'I think the correct answer is $answerLabel, but I am not 100% sure!';
  }

  @override
  String get audience => 'Audience';

  @override
  String get call => 'Call';

  @override
  String get fiftyFifty => '50:50';

  @override
  String get groupProjectInfo =>
      'Group project information';

  @override
  String get courseName => 'Course name';

  @override
  String get courseValue => 'Mobile Device Programming';

  @override
  String get topic => 'Topic';

  @override
  String get topicValue =>
      'Who Wants to Be a Millionaire Game';

  @override
  String get instructor => 'Instructor';

  @override
  String get instructorValue => 'PhD Nguyen Xuan Que';

  @override
  String get classCode => 'Class code';

  @override
  String get members => 'Members';

  @override
  String get githubRepo => 'GitHub repository';

  @override
  String get unableToOpenRepo =>
      'Unable to open GitHub repository.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get soundOn => 'On';

  @override
  String get soundMuted => 'Muted';

  @override
  String get soundEnabled => 'Sound';

  @override
  String get group13Footer => 'Group 13 · LTTBDD';
}
