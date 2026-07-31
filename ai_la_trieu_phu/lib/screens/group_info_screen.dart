import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/language_provider.dart';

class GroupInfoScreen extends StatelessWidget {
  const GroupInfoScreen({super.key});

  static const String _githubRepo =
      'https://github.com/tunngc0941/2025_2026_3_2_LTTBDD_N01_Nhom_13';

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isVi = lang.isVietnamese;

    final title = isVi
        ? 'Thông tin bài tập lớn'
        : 'Group project information';
    final courseLabel = isVi
        ? 'Tên môn học'
        : 'Course name';
    final courseValue = isVi
        ? 'Lập trình cho thiết bị di động'
        : 'Mobile Device Programming';
    final topicLabel = isVi ? 'Đề tài' : 'Topic';
    final topicValue = isVi
        ? 'Trò chơi Ai Là Triệu Phú'
        : 'Who Wants to Be a Millionaire Game';
    final instructorLabel = isVi
        ? 'Giảng viên hướng dẫn'
        : 'Instructor';
    final instructorValue = isVi
        ? 'ThS Nguyễn Xuân Quế'
        : 'MSc Nguyen Xuan Que';
    final classCodeLabel = isVi
        ? 'Mã lớp học'
        : 'Class code';
    final classCodeValue = 'LTTBDD_N01_Nhom_13';
    final membersLabel = isVi
        ? 'Danh sách thành viên'
        : 'Members';
    final githubLabel = isVi
        ? 'GitHub repository'
        : 'GitHub repository';
    final backLabel = isVi ? 'Quay lại' : 'Back';

    final members = <Map<String, String>>[
      {
        'id': '24100498',
        'name': 'Đào Bá Tuấn Ngọc',
        'role': isVi ? 'Leader' : 'Leader',
      },
      {
        'id': '24100438',
        'name': 'Đỗ Công Tiến',
        'role': isVi ? 'Member' : 'Member',
      },
      {
        'id': '24100496',
        'name': 'Đào Sơn Tùng',
        'role': isVi ? 'Member' : 'Member',
      },
    ];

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
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () =>
                          Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.white,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Color(0xFFFFD700),
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    24,
                  ),
                  child: Column(
                    children: [
                      _InfoCard(
                        title: courseLabel,
                        value: courseValue,
                      ),
                      const SizedBox(height: 12),
                      _InfoCard(
                        title: topicLabel,
                        value: topicValue,
                      ),
                      const SizedBox(height: 12),
                      _InfoCard(
                        title: instructorLabel,
                        value: instructorValue,
                      ),
                      const SizedBox(height: 12),
                      _InfoCard(
                        title: classCodeLabel,
                        value: classCodeValue,
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1a3a6e),
                          borderRadius:
                              BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              membersLabel,
                              style: const TextStyle(
                                color: Color(0xFFFFD700),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...members.map(
                              (member) => Container(
                                margin:
                                    const EdgeInsets.only(
                                      bottom: 10,
                                    ),
                                padding:
                                    const EdgeInsets.all(
                                      12,
                                    ),
                                decoration: BoxDecoration(
                                  color: Colors.white
                                      .withValues(
                                        alpha: 0.08,
                                      ),
                                  borderRadius:
                                      BorderRadius.circular(
                                        12,
                                      ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,
                                        children: [
                                          Text(
                                            '${member['id']} • ${member['name']}',
                                            style: const TextStyle(
                                              color: Colors
                                                  .white,
                                              fontWeight:
                                                  FontWeight
                                                      .w600,
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 4,
                                          ),
                                          Text(
                                            member['role'] ??
                                                '',
                                            style: const TextStyle(
                                              color: Colors
                                                  .white70,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1a3a6e),
                          borderRadius:
                              BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              githubLabel,
                              style: const TextStyle(
                                color: Color(0xFFFFD700),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: () async {
                                final uri = Uri.parse(
                                  _githubRepo,
                                );
                                if (await canLaunchUrl(
                                  uri,
                                )) {
                                  await launchUrl(
                                    uri,
                                    mode: LaunchMode
                                        .externalApplication,
                                  );
                                }
                              },
                              child: Text(
                                _githubRepo,
                                style: const TextStyle(
                                  color: Colors
                                      .lightBlueAccent,
                                  decoration: TextDecoration
                                      .underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                          ),
                          label: Text(backLabel),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(
                              0xFFFFD700,
                            ),
                            foregroundColor: Colors.black,
                            padding:
                                const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.value,
  });

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1a3a6e),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
