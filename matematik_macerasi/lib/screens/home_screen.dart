import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../data/math_content.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_badge.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/forest_background.dart';
import '../widgets/fox_mascot.dart';
import '../widgets/ui_kit.dart';
import 'game_select_screen.dart';
import 'profile_screen.dart';
import 'themes_screen.dart';

/// Ana İskelet + Ana Sayfa (sqflite profil, kazanım ilerlemesi ve günlük hedef bağlantılı).
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialProfile});

  final UserProfile? initialProfile;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  UserProfile? _profile;
  int _todayGames = 0;
  int _completedOutcomes = 0;

  @override
  void initState() {
    super.initState();
    _profile = widget.initialProfile;
    _refreshFromDb();
  }

  Future<void> _refreshFromDb() async {
    final p = await DatabaseHelper.instance.getActiveProfile();
    final today = await DatabaseHelper.instance.getTodayGameCount();
    final progressMap = await DatabaseHelper.instance.getOutcomeProgressMap();
    final activeGrade = (p ?? _profile)?.grade ?? 1;
    final gradeOutcomes = outcomesForGrade(activeGrade);
    final completed = gradeOutcomes
        .where((o) => progressMap[o.code]?.isCompleted ?? false)
        .length;

    if (!mounted) return;
    setState(() {
      if (p != null) _profile = p;
      _todayGames = today;
      _completedOutcomes = completed;
    });
  }

  void _selectTab(int index) {
    setState(() => _tabIndex = index);
    if (index == 0) _refreshFromDb();
  }

  Future<void> _editProfile() async {
    final updated = await Navigator.of(context).push<UserProfile>(
      MaterialPageRoute(
        builder: (_) => ProfileScreen(
          existingProfile: _profile,
          isFirstSetup: false,
        ),
      ),
    );
    if (updated != null && mounted) {
      setState(() => _profile = updated);
      await _refreshFromDb();
    }
  }

  Future<void> _openThemes() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ThemesScreen(profile: _profile),
      ),
    );
    await _refreshFromDb();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ForestBackground(
        child: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _tabIndex,
            children: [
              HomeTab(
                profile: _profile,
                todayGames: _todayGames,
                completedOutcomes: _completedOutcomes,
                onNavigateTab: _selectTab,
                onEditProfile: _editProfile,
                onOpenThemes: _openThemes,
              ),
              GameSelectView(
                profile: _profile,
                onGameCompleted: _refreshFromDb,
              ),
              _PlaceholderTab(
                character: _profile?.avatar ?? 'fox',
                title: 'Profilim & İlerlemem',
                message:
                    'Puanlar, rozetler ve tamamlanan MEB kazanımları burada yer alacak.',
              ),
              _PlaceholderTab(
                character: _profile?.avatar ?? 'fox',
                title: 'Veli Paneli',
                message: 'Ebeveyn öğrenme raporu ve ayarlar burada olacak.',
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _tabIndex,
        onTap: _selectTab,
      ),
    );
  }
}

/// 3. ANA SAYFA – Öğrencinin müfredat kazanım ilerlemesini, yıldızlarını ve günlük hedefini gösterir.
class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.profile,
    required this.todayGames,
    required this.completedOutcomes,
    required this.onNavigateTab,
    required this.onEditProfile,
    required this.onOpenThemes,
  });

  final UserProfile? profile;
  final int todayGames;
  final int completedOutcomes;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onEditProfile;
  final VoidCallback onOpenThemes;

  @override
  Widget build(BuildContext context) {
    final nickname = profile?.nickname ?? 'Minik Kaşif';
    final avatar = profile?.avatar ?? 'fox';
    final grade = profile?.grade ?? 1;
    final stars = profile?.stars ?? 0;
    final totalOutcomes = outcomesForGrade(grade).length;
    const dailyGoal = 3;
    final clampedToday = todayGames.clamp(0, dailyGoal);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
          child: Row(
            children: [
              GestureDetector(
                onTap: onEditProfile,
                child: AvatarBadge(avatar: avatar, size: 54),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: onEditProfile,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Merhaba,',
                            style: AppTheme.font(
                              size: 14,
                              color: AppColors.textSoft,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: grade == 1
                                  ? AppColors.pastelOf(AppColors.pink)
                                  : AppColors.pastelOf(AppColors.green),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$grade. Sınıf',
                              style: AppTheme.font(
                                size: 11,
                                weight: FontWeight.w700,
                                color: AppColors.text,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '$nickname!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.font(
                          size: 20,
                          weight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              StarChip(count: stars),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Column(
              children: [
                const WoodSign(
                  'Matematik\nMaceran Devam Ediyor!',
                  fontSize: 19,
                ),
                const SizedBox(height: 4),
                FoxMascot(
                  character: avatar,
                  size: 136,
                  pose: todayGames >= dailyGoal ? FoxPose.cheer : FoxPose.wave,
                ),
                const SizedBox(height: 4),

                // Öğrencinin İlerleme Kartı (Kazanım İlerlemesi + Günlük Hedef)
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(240),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.white, width: 2.5),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.school_rounded,
                            color: AppColors.greenDark,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Tamamlanan Kazanım: $completedOutcomes / $totalOutcomes',
                              style: AppTheme.font(
                                size: 14.5,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: totalOutcomes == 0
                              ? 0
                              : completedOutcomes / totalOutcomes,
                          minHeight: 9,
                          backgroundColor: AppColors.pastelOf(AppColors.green),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.green,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            todayGames >= dailyGoal
                                ? Icons.emoji_events_rounded
                                : Icons.flag_rounded,
                            color: todayGames >= dailyGoal
                                ? AppColors.starDark
                                : AppColors.orange,
                            size: 18,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            todayGames >= dailyGoal
                                ? 'Günlük Hedef Tamamlandı!'
                                : 'Günlük Hedef: $clampedToday / $dailyGoal etkinlik',
                            style: AppTheme.font(
                              size: 13.5,
                              weight: FontWeight.w700,
                              color: AppColors.textSoft,
                            ),
                          ),
                          const SizedBox(width: 6),
                          for (var i = 0; i < dailyGoal; i++)
                            Icon(
                              i < clampedToday
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: i < clampedToday
                                  ? AppColors.star
                                  : AppColors.locked,
                              size: 18,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                BigButton(
                  label: 'Yolculuğa Devam Et',
                  icon: Icons.route_rounded,
                  color: AppColors.orange,
                  height: 62,
                  fontSize: 21,
                  onTap: onOpenThemes,
                ),
                const SizedBox(height: 10),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.72,
                  children: [
                    PastelMenuCard(
                      title: 'Konularım',
                      icon: Icons.menu_book_rounded,
                      color: AppColors.purple,
                      onTap: onOpenThemes,
                    ),
                    PastelMenuCard(
                      title: 'Oyunlar',
                      icon: Icons.sports_esports_rounded,
                      color: AppColors.green,
                      onTap: () => onNavigateTab(1),
                    ),
                    PastelMenuCard(
                      title: 'Profilim',
                      icon: Icons.emoji_events_rounded,
                      color: AppColors.blue,
                      iconColor: AppColors.starDark,
                      onTap: () => onNavigateTab(2),
                    ),
                    PastelMenuCard(
                      title: 'Veli',
                      icon: Icons.people_alt_rounded,
                      color: AppColors.pink,
                      onTap: () => onNavigateTab(3),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({
    required this.character,
    required this.title,
    required this.message,
  });

  final String character;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            WoodSign(title, fontSize: 24),
            const SizedBox(height: 20),
            FoxMascot(character: character, size: 150, pose: FoxPose.idle),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: AppTheme.font(size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}