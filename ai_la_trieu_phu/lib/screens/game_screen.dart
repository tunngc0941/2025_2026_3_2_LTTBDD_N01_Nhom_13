import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';
import '../providers/language_provider.dart';
import '../data/services/audio_service.dart';
import '../data/services/leaderboard_service.dart';
import 'result_screen.dart';

/// Màn hình gameplay chính: hiển thị câu hỏi, đáp án, thang tiền, và trợ giúp.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _flashCtrl;
  late Animation<Color?> _flashAnim;
  bool _showAudienceChart = false;
  Map<int, int> _audienceData = {};

  static const _optionLabels = ['A', 'B', 'C', 'D'];

  // Màu trạng thái đáp án
  static const _colorNormal = Color(0xFF1a3a6e);
  static const _colorSelected = Color(0xFF4a90d9);
  static const _colorCorrect = Color(0xFF2e7d32);
  static const _colorWrong = Color(0xFFc62828);

  @override
  void initState() {
    super.initState();
    _flashCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _flashAnim = ColorTween(
      begin: Colors.transparent,
      end: Colors.white24,
    ).animate(_flashCtrl);

    // Phát nhạc nền câu đầu
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final idx = context.read<GameProvider>().currentIndex;
      AudioService().playBackground(idx);
    });
  }

  @override
  void dispose() {
    _flashCtrl.dispose();
    super.dispose();
  }

  Future<void> _onAnswerTap(int index) async {
    final game = context.read<GameProvider>();
    if (game.status != GameStatus.playing) return;
    if (game.hiddenOptions.contains(index)) return;

    final isCorrect = game.selectAnswer(index);

    if (isCorrect) {
      await AudioService().playCorrect();
      // Nếu câu là mốc an toàn → phát milestone
      if (kSafeHavenIndices.contains(game.currentIndex)) {
        await AudioService().playMilestone();
      }
    } else {
      await AudioService().playWrong();
    }

    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;

    if (isCorrect) {
      if (game.isLastQuestion) {
        _goToResult();
      } else {
        game.nextQuestion();
        _showAudienceChart = false;
        await AudioService().playBackground(game.currentIndex);
      }
    } else {
      game.triggerGameOver();
      _goToResult();
    }
  }

  void _goToResult() {
    final game = context.read<GameProvider>();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ResultScreen()),
    );
  }

  // ─── Trợ giúp ────────────────────────────────────────────────

  void _onFiftyFifty() {
    final game = context.read<GameProvider>();
    if (game.usedFiftyFifty) return;
    game.useFiftyFifty();
  }

  void _onPhoneAFriend() {
    final game = context.read<GameProvider>();
    if (game.usedPhoneAFriend) return;
    game.usePhoneAFriend();
    final correct = game.currentQuestion!.correctAnswerIndex;
    final label = _optionLabels[correct];
    showDialog(
      context: context,
      builder: (_) => _FriendCallDialog(answerLabel: label),
    );
  }

  void _onAudiencePoll() {
    final game = context.read<GameProvider>();
    if (game.usedAudiencePoll) return;
    game.useAudiencePoll();
    setState(() {
      _audienceData = game.generateAudienceData();
      _showAudienceChart = true;
    });
  }

  // ─── Walk away ───────────────────────────────────────────────
  void _walkAway() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF16213e),
        title: Text(
          context.read<LanguageProvider>().isVietnamese
              ? 'Bỏ cuộc?'
              : 'Walk away?',
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          context.read<LanguageProvider>().isVietnamese
              ? 'Bạn sẽ nhận được ${context.read<GameProvider>().guaranteedPrize}.'
              : 'You will take ${context.read<GameProvider>().guaranteedPrize}.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Huỷ', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<GameProvider>().walkAway();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ResultScreen()),
              );
            },
            child: const Text(
              'Đồng ý',
              style: TextStyle(color: Color(0xFFFFD700)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<GameProvider, LanguageProvider>(
      builder: (context, game, lang, _) {
        final question = game.currentQuestion;
        if (question == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final isVi = lang.isVietnamese;

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0a0a2e),
                  Color(0xFF16213e),
                  Color(0xFF0f3460),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // ─── Header ──────────────────────────────────
                  _buildHeader(game, isVi),

                  // ─── Thang tiền (bên phải) ───────────────────
                  _buildMoneyBadge(game),

                  const SizedBox(height: 8),

                  // ─── Câu hỏi ──────────────────────────────────
                  _buildQuestionCard(question.question),

                  // ─── Khán giả chart ───────────────────────────
                  if (_showAudienceChart) _buildAudienceChart(question),

                  const Spacer(),

                  // ─── Đáp án ───────────────────────────────────
                  _buildAnswerGrid(game, question),

                  const SizedBox(height: 16),

                  // ─── Trợ giúp ────────────────────────────────
                  _buildLifelines(game, isVi),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(GameProvider game, bool isVi) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${isVi ? 'Câu' : 'Q'} ${game.currentIndex + 1}/15',
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextButton.icon(
            onPressed: _walkAway,
            icon: const Icon(
              Icons.exit_to_app,
              color: Colors.white54,
              size: 18,
            ),
            label: Text(
              isVi ? 'Bỏ cuộc' : 'Walk away',
              style: const TextStyle(color: Colors.white54, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoneyBadge(GameProvider game) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        game.currentPrize,
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildQuestionCard(String questionText) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1a3a6e),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFD700), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55FFD700),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Text(
        questionText,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildAnswerGrid(GameProvider game, question) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildOptionTile(game, 0, question)),
              const SizedBox(width: 8),
              Expanded(child: _buildOptionTile(game, 1, question)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildOptionTile(game, 2, question)),
              const SizedBox(width: 8),
              Expanded(child: _buildOptionTile(game, 3, question)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOptionTile(GameProvider game, int index, question) {
    final isHidden = game.hiddenOptions.contains(index);
    if (isHidden) return const SizedBox(height: 56);

    Color bgColor = _colorNormal;
    if (game.status == GameStatus.answered) {
      if (index == question.correctAnswerIndex) {
        bgColor = _colorCorrect;
      } else if (index == game.selectedAnswerIndex) {
        bgColor = _colorWrong;
      }
    } else if (game.selectedAnswerIndex == index) {
      bgColor = _colorSelected;
    }

    return GestureDetector(
      onTap: () => _onAnswerTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF4a90d9), width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: Color(0xFFFFD700),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  _optionLabels[index],
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                index < question.options.length
                    ? question.options[index]
                    : '',
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLifelines(GameProvider game, bool isVi) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _LifelineBtn(
          image: 'assets/images/delete.png',
          label: '50:50',
          used: game.usedFiftyFifty,
          onTap: _onFiftyFifty,
        ),
        _LifelineBtn(
          image: 'assets/images/telephone.png',
          label: isVi ? 'Gọi bạn' : 'Call',
          used: game.usedPhoneAFriend,
          onTap: _onPhoneAFriend,
        ),
        _LifelineBtn(
          image: 'assets/images/audience.png',
          label: isVi ? 'Khán giả' : 'Audience',
          used: game.usedAudiencePoll,
          onTap: _onAudiencePoll,
        ),
      ],
    );
  }

  Widget _buildAudienceChart(question) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(question.options.length, (i) {
          final pct = _audienceData[i] ?? 0;
          return Column(
            children: [
              Text(
                '$pct%',
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                width: 36,
                height: pct.toDouble() * 0.6 + 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF4a90d9),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _optionLabels[i],
                style: const TextStyle(
                  color: Color(0xFFFFD700),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

// ─── Reusable widgets ─────────────────────────────────────────────────────────

class _LifelineBtn extends StatelessWidget {
  const _LifelineBtn({
    required this.image,
    required this.label,
    required this.used,
    required this.onTap,
  });

  final String image;
  final String label;
  final bool used;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: used ? 0.35 : 1.0,
      child: GestureDetector(
        onTap: used ? null : onTap,
        child: Column(
          children: [
            Image.asset(image, width: 44, height: 44),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _FriendCallDialog extends StatelessWidget {
  const _FriendCallDialog({required this.answerLabel});
  final String answerLabel;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF16213e),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Row(
        children: [
          Icon(Icons.phone, color: Color(0xFFFFD700)),
          SizedBox(width: 8),
          Text('Gọi bạn bè', style: TextStyle(color: Colors.white)),
        ],
      ),
      content: Text(
        'Tôi nghĩ câu trả lời đúng là $answerLabel, nhưng tôi không chắc 100%!',
        style: const TextStyle(color: Colors.white70),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK', style: TextStyle(color: Color(0xFFFFD700))),
        ),
      ],
    );
  }
}
