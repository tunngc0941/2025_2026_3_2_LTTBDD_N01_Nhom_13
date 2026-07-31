import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';
import '../providers/language_provider.dart';
import '../data/services/audio_service.dart';
import 'game_screen.dart';
import 'group_info_screen.dart';
import 'leaderboard_screen.dart';
import 'settings_screen.dart';

/// Màn hình chính (Home) hiển thị khi mở ứng dụng.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.06)
        .animate(
          CurvedAnimation(
            parent: _pulseCtrl,
            curve: Curves.easeInOut,
          ),
        );

    // Phát nhạc chào mừng
    AudioService().playGreeting();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _startGame() async {
    final langCode = context
        .read<LanguageProvider>()
        .langCode;
    final gameProvider = context.read<GameProvider>();
    await gameProvider.startGame(langCode);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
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
              // ─── Header: Settings + Language toggle ───────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    // Settings
                    _IconBtn(
                      icon: 'assets/images/settings.png',
                      tooltip: isVi
                          ? 'Cài đặt'
                          : 'Settings',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const SettingsScreen(),
                        ),
                      ),
                    ),
                    // Language toggle
                    GestureDetector(
                      onTap: lang.toggleLanguage,
                      child: Image.asset(
                        isVi
                            ? 'assets/images/vn_flag.png'
                            : 'assets/images/uk_flag.png',
                        width: 40,
                        height: 40,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // ─── Logo pulsing ──────────────────────────────────
              ScaleTransition(
                scale: _pulseAnim,
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 220,
                ),
              ),

              const SizedBox(height: 24),

              // ─── Title ────────────────────────────────────────
              Text(
                isVi
                    ? 'AI LÀ TRIỆU PHÚ'
                    : 'WHO WANTS TO BE A MILLIONAIRE',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  shadows: [
                    Shadow(
                      color: Color(0xFFFF8C00),
                      blurRadius: 12,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // ─── Nút chơi ────────────────────────────────────
              _GoldButton(
                label: isVi ? 'BẮT ĐẦU CHƠI' : 'PLAY NOW',
                onTap: _startGame,
              ),

              const SizedBox(height: 16),

              // ─── Cài đặt ─────────────────────────────────────
              _GoldButton(
                label: isVi ? 'CÀI ĐẶT' : 'SETTINGS',
                outline: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SettingsScreen(),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ─── Thông tin nhóm ──────────────────────────────
              _GoldButton(
                label: isVi
                    ? 'THÔNG TIN NHÓM'
                    : 'GROUP INFO',
                outline: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const GroupInfoScreen(),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ─── Bảng xếp hạng ───────────────────────────────
              _GoldButton(
                label: isVi
                    ? 'BẢNG XẾP HẠNG'
                    : 'LEADERBOARD',
                outline: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const LeaderboardScreen(),
                  ),
                ),
              ),

              const Spacer(),

              // Footer
              Text(
                isVi
                    ? 'Nhóm 13 · LTTBDD'
                    : 'Group 13 · LTTBDD',
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Reusable widgets ─────────────────────────────────────────────────────────

class _IconBtn extends StatelessWidget {
  const _IconBtn({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final String icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Image.asset(icon, width: 32, height: 32),
        ),
      ),
    );
  }
}

class _GoldButton extends StatelessWidget {
  const _GoldButton({
    required this.label,
    required this.onTap,
    this.outline = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool outline;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 40,
        vertical: 6,
      ),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: outline
                ? null
                : const LinearGradient(
                    colors: [
                      Color(0xFFFFD700),
                      Color(0xFFFF8C00),
                    ],
                  ),
            border: outline
                ? Border.all(
                    color: const Color(0xFFFFD700),
                    width: 2,
                  )
                : null,
            borderRadius: BorderRadius.circular(32),
            boxShadow: outline
                ? null
                : [
                    const BoxShadow(
                      color: Color(0xAAFF8C00),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: outline
                  ? const Color(0xFFFFD700)
                  : Colors.black,
              fontWeight: FontWeight.w800,
              fontSize: 16,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
