import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';
import '../providers/language_provider.dart';
import '../data/services/leaderboard_service.dart';
import '../data/services/audio_service.dart';
import 'home_screen.dart';

/// Màn hình kết quả sau khi game kết thúc.
class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _nameCtrl =
      TextEditingController();
  late AnimationController _scaleCtrl;
  late Animation<double> _scaleAnim;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _scaleAnim = CurvedAnimation(
      parent: _scaleCtrl,
      curve: Curves.elasticOut,
    );

    // Phát nhạc kết thúc
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final game = context.read<GameProvider>();
      if (game.status == GameStatus.finished) {
        AudioService().playFinish();
      } else {
        AudioService().stopBackground();
      }
    });
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveScore() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final game = context.read<GameProvider>();
    final entry = LeaderboardEntry(
      name: name,
      prize: game.currentPrize,
      questionReached: game.currentIndex + 1,
      date: DateTime.now(),
    );
    await LeaderboardService().addEntry(entry);
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã lưu điểm số!'),
        backgroundColor: Color(0xFF2e7d32),
      ),
    );
  }

  void _goHome() {
    context.read<GameProvider>().reset();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<GameProvider, LanguageProvider>(
      builder: (context, game, lang, _) {
        final isVi = lang.isVietnamese;
        final isWin = game.status == GameStatus.finished;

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
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // ─── Icon kết quả ─────────────────────────
                      ScaleTransition(
                        scale: _scaleAnim,
                        child: Icon(
                          isWin
                              ? Icons.emoji_events
                              : Icons
                                    .sentiment_dissatisfied,
                          size: 100,
                          color: isWin
                              ? const Color(0xFFFFD700)
                              : const Color(0xFFe53935),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ─── Tiêu đề ──────────────────────────────
                      Text(
                        isWin
                            ? (isVi
                                  ? 'CHÚC MỪNG!'
                                  : 'CONGRATULATIONS!')
                            : (isVi
                                  ? 'TIẾC QUÁ!'
                                  : 'GAME OVER!'),
                        style: TextStyle(
                          color: isWin
                              ? const Color(0xFFFFD700)
                              : const Color(0xFFe53935),
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ─── Số tiền ──────────────────────────────
                      Text(
                        isVi
                            ? 'Bạn đã đạt được:'
                            : 'You have won:',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isWin
                            ? game.currentPrize
                            : game.guaranteedPrize,
                        style: const TextStyle(
                          color: Color(0xFFFFD700),
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                      const SizedBox(height: 8),
                      Text(
                        '${isVi ? 'Câu' : 'Question'} ${game.currentIndex + 1}/15',
                        style: const TextStyle(
                          color: Colors.white54,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // ─── Lưu điểm ─────────────────────────────
                      if (!_saved) ...[
                        TextField(
                          controller: _nameCtrl,
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                          decoration: InputDecoration(
                            hintText: isVi
                                ? 'Nhập tên của bạn...'
                                : 'Enter your name...',
                            hintStyle: const TextStyle(
                              color: Colors.white38,
                            ),
                            filled: true,
                            fillColor: const Color(
                              0xFF1a3a6e,
                            ),
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            prefixIcon: const Icon(
                              Icons.person,
                              color: Color(0xFFFFD700),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _ActionButton(
                          label: isVi
                              ? 'LƯU ĐIỂM'
                              : 'SAVE SCORE',
                          icon: Icons.save,
                          onTap: _saveScore,
                          color: const Color(0xFF1a3a6e),
                          borderColor: const Color(
                            0xFFFFD700,
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),

                      // ─── Về màn hình chính ──────────────────────
                      _ActionButton(
                        label: isVi
                            ? 'VỀ MÀN HÌNH CHÍNH'
                            : 'BACK TO HOME',
                        icon: Icons.home,
                        onTap: _goHome,
                        color: const Color(0xFF1a3a6e),
                        borderColor: const Color(
                          0xFFFFD700,
                        ),
                      ),

                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.gradient,
    this.color,
    this.borderColor,
    this.textColor = Colors.white,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Gradient? gradient;
  final Color? color;
  final Color? borderColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: gradient,
          color: color,
          borderRadius: BorderRadius.circular(32),
          border: borderColor != null
              ? Border.all(color: borderColor!, width: 2)
              : null,
          boxShadow: gradient != null
              ? [
                  const BoxShadow(
                    color: Color(0xAAFF8C00),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w800,
                fontSize: 15,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
