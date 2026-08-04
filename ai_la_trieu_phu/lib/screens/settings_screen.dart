import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/language_provider.dart';
import '../data/services/audio_service.dart';
import '../l10n/app_localizations.dart';

/// Màn hình cài đặt: bật/tắt âm thanh và chọn ngôn ngữ.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() =>
      _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isMuted = false;

  @override
  void initState() {
    super.initState();
    _isMuted = AudioService().isMuted;
  }

  Future<void> _toggleMute() async {
    await AudioService().toggleMute();
    setState(() => _isMuted = AudioService().isMuted);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isVi = lang.isVietnamese;
    final l10n = AppLocalizations.of(context)!;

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── AppBar ───────────────────────────────────────
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    l10n.settingsTitle.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFFFFD700),
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),

              const Divider(color: Colors.white24),

              // ─── Âm thanh ─────────────────────────────────────
              _SettingTile(
                icon: _isMuted
                    ? Icons.volume_off
                    : Icons.volume_up,
                title: l10n.sound,
                subtitle: _isMuted
                    ? l10n.soundMuted
                    : l10n.soundOn,
                trailing: Switch(
                  value: !_isMuted,
                  onChanged: (_) => _toggleMute(),
                  activeThumbColor: const Color(0xFFFFD700),
                ),
              ),

              // ─── Ngôn ngữ ─────────────────────────────────────
              _SettingTile(
                icon: Icons.language,
                title: l10n.language,
                subtitle: isVi
                    ? l10n.vietnamese
                    : l10n.english,
                trailing: GestureDetector(
                  onTap: lang.toggleLanguage,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        isVi
                            ? 'assets/images/vn_flag.png'
                            : 'assets/images/uk_flag.png',
                        width: 32,
                        height: 32,
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.swap_horiz,
                        color: Color(0xFFFFD700),
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // Footer
              Center(
                child: Text(
                  l10n.group13Footer,
                  style: const TextStyle(
                    color: Colors.white24,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 6,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1a3a6e),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFFFFD700),
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
