import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/question.dart';
import '../providers/game_provider.dart';
import '../providers/language_provider.dart';
import '../data/services/audio_service.dart';
import '../l10n/app_localizations.dart';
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
  Timer? _questionTimer;
  int _remainingSeconds = 30;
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

    _remainingSeconds = 30;

    // Phát nhạc nền câu đầu
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final idx = context.read<GameProvider>().currentIndex;
      AudioService().playBackground(idx);
      _startQuestionTimer();
    });
  }

  @override
  void dispose() {
    _stopQuestionTimer();
    _flashCtrl.dispose();
    super.dispose();
  }

  void _startQuestionTimer() {
    _stopQuestionTimer();
    _remainingSeconds = 30;
    _questionTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (_remainingSeconds <= 1) {
          timer.cancel();
          _remainingSeconds = 0;
          setState(() {});
          _handleQuestionTimeout();
          return;
        }

        _remainingSeconds--;
        setState(() {});
      },
    );
  }

  void _stopQuestionTimer() {
    _questionTimer?.cancel();
    _questionTimer = null;
  }

  void _handleQuestionTimeout() {
    final game = context.read<GameProvider>();
    if (game.status != GameStatus.playing) return;

    game.triggerGameOver();
    _goToResult();
  }

  Future<void> _onAnswerTap(int index) async {
    final game = context.read<GameProvider>();
    if (game.status != GameStatus.playing) return;
    if (game.hiddenOptions.contains(index)) return;

    _stopQuestionTimer();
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

    await Future.delayed(
      const Duration(milliseconds: 1800),
    );
    if (!mounted) return;

    if (isCorrect) {
      if (game.isLastQuestion) {
        _goToResult();
      } else {
        game.nextQuestion();
        _showAudienceChart = false;
        _startQuestionTimer();
        await AudioService().playBackground(
          game.currentIndex,
        );
      }
    } else {
      game.triggerGameOver();
      _goToResult();
    }
  }

  void _goToResult() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const ResultScreen(),
      ),
    );
  }

  // ─── Trợ giúp ────────────────────────────────────────────────

  void _onFiftyFifty() {
    context.read<GameProvider>().useFiftyFifty();
  }

  void _onPhoneAFriend() {
    final game = context.read<GameProvider>();
    if (game.usedPhoneAFriend) return;
    game.usePhoneAFriend();
    final correct =
        game.currentQuestion!.correctAnswerIndex;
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
    _stopQuestionTimer();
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
            child: const Text(
              'Huỷ',
              style: TextStyle(color: Colors.white54),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<GameProvider>().walkAway();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const ResultScreen(),
                ),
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
        final l10n = AppLocalizations.of(context)!;
        if (question == null) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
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

                  // ─── Thang tiền hiện tại ──────────────────────
                  _buildMoneyBadge(game),

                  const SizedBox(height: 8),

                  Expanded(
                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              // ─── Câu hỏi ────────────────────────────
                              _buildQuestionCard(
                                question.question,
                              ),

                              // ─── Khán giả chart ─────────────────────
                              if (_showAudienceChart)
                                _buildAudienceChart(
                                  question,
                                ),

                              // ─── Đáp án ─────────────────────────────
                              _buildAnswerGrid(
                                game,
                                question,
                              ),

                              const SizedBox(height: 16),

                              // ─── Trợ giúp ────────────────────────────
                              _buildLifelines(game, isVi),

                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Padding(
                          padding: const EdgeInsets.only(
                            right: 8,
                            bottom: 8,
                          ),
                          child: PrizeLadderWidget(
                            currentQuestionNumber:
                                game.currentIndex + 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(GameProvider game, bool isVi) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                '${l10n.questionLabel} ${game.currentIndex + 1}/15',
                style: const TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 10),
              _buildCountdownBadge(),
            ],
          ),
          TextButton.icon(
            onPressed: _walkAway,
            icon: const Icon(
              Icons.exit_to_app,
              color: Colors.white54,
              size: 18,
            ),
            label: Text(
              l10n.walkAway,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountdownBadge() {
    final isLow = _remainingSeconds <= 10;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: isLow
            ? const Color(0xFF7f1d1d)
            : const Color(0xFF15396b),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isLow
              ? const Color(0xFFFFB4B4)
              : const Color(0xFF8ac4ff),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.timer_rounded,
            size: 16,
            color: isLow
                ? const Color(0xFFFFE0E0)
                : const Color(0xFFd7ecff),
          ),
          const SizedBox(width: 6),
          Text(
            '$_remainingSeconds s',
            style: TextStyle(
              color: isLow
                  ? Colors.white
                  : const Color(0xFFFFD700),
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoneyBadge(GameProvider game) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 6,
      ),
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
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1a3a6e),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFFD700),
          width: 1.5,
        ),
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

  Widget _buildAnswerGrid(
    GameProvider game,
    Question question,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildOptionTile(game, 0, question),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildOptionTile(game, 1, question),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildOptionTile(game, 2, question),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildOptionTile(game, 3, question),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOptionTile(
    GameProvider game,
    int index,
    Question question,
  ) {
    final isHidden = game.hiddenOptions.contains(index);
    if (isHidden) return const SizedBox(height: 56);

    Gradient gradient = const LinearGradient(
      colors: [Color(0xFF234f8b), Color(0xFF17325b)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    Color borderColor = const Color(0xFF6ec1ff);
    Color labelColor = Colors.white;

    if (game.status == GameStatus.answered) {
      if (index == question.correctAnswerIndex) {
        gradient = const LinearGradient(
          colors: [Color(0xFF2e8b57), Color(0xFF1c5e38)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        borderColor = const Color(0xFF9effa1);
        labelColor = Colors.white;
      } else if (index == game.selectedAnswerIndex) {
        gradient = const LinearGradient(
          colors: [Color(0xFFb63a3a), Color(0xFF7f1d1d)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        borderColor = const Color(0xFFFF9D9D);
        labelColor = Colors.white;
      }
    } else if (game.selectedAnswerIndex == index) {
      gradient = const LinearGradient(
        colors: [Color(0xFF4a90d9), Color(0xFF2e5d92)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
      borderColor = const Color(0xFFFFD700);
      labelColor = Colors.white;
    }

    return GestureDetector(
      onTap: () => _onAnswerTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: borderColor,
            width: 1.6,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x660a0a2e),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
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
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: labelColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLifelines(GameProvider game, bool isVi) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: const Color(0x6616213e),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0x55FFD700),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _LifelineBtn(
            image: 'assets/images/delete.png',
            label: l10n.fiftyFifty,
            used: game.usedFiftyFifty,
            onTap: _onFiftyFifty,
          ),
          _LifelineBtn(
            image: 'assets/images/telephone.png',
            label: l10n.call,
            used: game.usedPhoneAFriend,
            onTap: _onPhoneAFriend,
          ),
          _LifelineBtn(
            image: 'assets/images/audience.png',
            label: l10n.audience,
            used: game.usedAudiencePoll,
            onTap: _onAudiencePoll,
          ),
        ],
      ),
    );
  }

  Widget _buildAudienceChart(Question question) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 6,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(question.options.length, (
          i,
        ) {
          final pct = _audienceData[i] ?? 0;
          return Column(
            children: [
              Text(
                '$pct%',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                ),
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
        child: SizedBox(
          width: 78,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(image, width: 42, height: 42),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PrizeLadderWidget extends StatelessWidget {
  const PrizeLadderWidget({
    super.key,
    required this.currentQuestionNumber,
  });

  final int currentQuestionNumber;

  @override
  Widget build(BuildContext context) {
    final prizeList = List<String>.from(
      kMoneyLadder.reversed,
    );

    return Container(
      width: 146,
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: const Color(0xAA0f3460),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0x55FFD700),
          width: 1,
        ),
      ),
      child: Column(
        children: List.generate(prizeList.length, (index) {
          final milestoneNo = 15 - index;
          final prize = prizeList[index];
          final isCurrent =
              milestoneNo == currentQuestionNumber;
          final isAnswered =
              milestoneNo < currentQuestionNumber;
          final isMilestone =
              milestoneNo == 5 ||
              milestoneNo == 10 ||
              milestoneNo == 15;

          Color bgColor;
          Color textColor;
          Color borderColor;
          if (isCurrent) {
            bgColor = const Color(0xFFFFD700);
            textColor = Colors.black;
            borderColor = const Color(0xFFFF8C00);
          } else if (isAnswered) {
            bgColor = const Color(0xFF1f7a3f);
            textColor = Colors.white;
            borderColor = const Color(0xFF2ecc71);
          } else {
            bgColor = const Color(0xFF213b66);
            textColor = const Color(0xFFd6e8ff);
            borderColor = const Color(0xFF3c5a8c);
          }

          if (isMilestone && !isCurrent) {
            borderColor = const Color(0xFFFF8C00);
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(
                horizontal: 6,
              ),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: borderColor,
                  width: isMilestone ? 1.8 : 1,
                ),
              ),
              child: Row(
                children: [
                  if (isMilestone)
                    const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: Icon(
                        Icons.star_rounded,
                        size: 12,
                        color: Color(0xFFFFF3C4),
                      ),
                    )
                  else
                    const SizedBox(width: 10),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.center,
                      child: Text(
                        '$milestoneNo: $prize',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 9.8,
                          fontWeight:
                              isCurrent || isMilestone
                              ? FontWeight.w900
                              : FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: const Row(
        children: [
          Icon(Icons.phone, color: Color(0xFFFFD700)),
          SizedBox(width: 8),
          Text(
            'Gọi bạn bè',
            style: TextStyle(color: Colors.white),
          ),
        ],
      ),
      content: Text(
        'Tôi nghĩ câu trả lời đúng là $answerLabel, nhưng tôi không chắc 100%!',
        style: const TextStyle(color: Colors.white70),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'OK',
            style: TextStyle(color: Color(0xFFFFD700)),
          ),
        ),
      ],
    );
  }
}
