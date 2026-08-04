// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi'])
    : super(locale);

  @override
  String get appTitle => 'Ai Là Triệu Phú';

  @override
  String get playNow => 'BẮT ĐẦU CHƠI';

  @override
  String get settings => 'CÀI ĐẶT';

  @override
  String get groupInfo => 'THÔNG TIN NHÓM';

  @override
  String get leaderboard => 'BẢNG XẾP HẠNG';

  @override
  String get startGame => 'BẮT ĐẦU';

  @override
  String get sound => 'Âm thanh';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get english => 'English';

  @override
  String get vietnamese => 'Tiếng Việt';

  @override
  String get home => 'Về màn hình chính';

  @override
  String get saveScore => 'LƯU ĐIỂM';

  @override
  String get enterName => 'Nhập tên của bạn...';

  @override
  String get savedScore => 'Đã lưu điểm số!';

  @override
  String get congratulations => 'CHÚC MỪNG!';

  @override
  String get gameOver => 'TIẾC QUÁ!';

  @override
  String get youWon => 'Bạn đã đạt được:';

  @override
  String get questionLabel => 'Câu';

  @override
  String get back => 'Quay lại';

  @override
  String get clearAll => 'Xóa tất cả';

  @override
  String get clearLeaderboardConfirm =>
      'Xóa bảng xếp hạng?';

  @override
  String get clearLeaderboardWarning =>
      'Tất cả điểm số sẽ bị xóa!';

  @override
  String get cancel => 'Huỷ';

  @override
  String get delete => 'Xóa';

  @override
  String get noScores => 'Chưa có điểm nào được lưu.';

  @override
  String get prize => 'Giải thưởng';

  @override
  String get name => 'Tên';

  @override
  String get questionReached => 'Câu';

  @override
  String get walkAway => 'Bỏ cuộc';

  @override
  String walkAwayConfirm(Object prize) {
    return 'Bạn sẽ nhận được $prize.';
  }

  @override
  String get agree => 'Đồng ý';

  @override
  String get callFriend => 'Gọi bạn bè';

  @override
  String callFriendHint(Object answerLabel) {
    return 'Tôi nghĩ câu trả lời đúng là $answerLabel, nhưng tôi không chắc 100%!';
  }

  @override
  String get audience => 'Khán giả';

  @override
  String get call => 'Gọi bạn';

  @override
  String get fiftyFifty => '50:50';

  @override
  String get groupProjectInfo => 'Thông tin bài tập lớn';

  @override
  String get courseName => 'Tên môn học';

  @override
  String get courseValue =>
      'Lập trình cho thiết bị di động';

  @override
  String get topic => 'Đề tài';

  @override
  String get topicValue => 'Trò chơi Ai Là Triệu Phú';

  @override
  String get instructor => 'Giảng viên hướng dẫn';

  @override
  String get instructorValue => 'TS Nguyễn Xuân Quế';

  @override
  String get classCode => 'Mã lớp học';

  @override
  String get members => 'Danh sách thành viên';

  @override
  String get githubRepo => 'GitHub repository';

  @override
  String get unableToOpenRepo =>
      'Không thể mở repository GitHub.';

  @override
  String get settingsTitle => 'CÀI ĐẶT';

  @override
  String get soundOn => 'Đang bật';

  @override
  String get soundMuted => 'Đã tắt tiếng';

  @override
  String get soundEnabled => 'Âm thanh';

  @override
  String get group13Footer => 'Nhóm 13 · LTTBDD';
}
