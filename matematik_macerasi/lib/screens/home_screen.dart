import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_badge.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/forest_background.dart';
import '../widgets/fox_mascot.dart';
import '../widgets/ui_kit.dart';
import 'profile_screen.dart';

/// Ana İskelet + Ana Sayfa (sqflite profil bağlantılı).
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialProfile});

  final UserProfile? initialProfile;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  UserProfile? _profile;

  @override
  void initState() {
    super.initState();
    _profile = widget.initialProfile;
    if (_profile == null) {
      _loadProfile();
    }
  }

  Future<void> _loadProfile() async {
    final p = await DatabaseHelper.instance.getActiveProfile();
    if (mounted && p != null) {
      setState(() => _profile = p);
    }
  }

  void _selectTab(int index) => setState(() => _tabIndex = index);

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
    }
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
                onNavigateTab: _selectTab,
                onEditProfile: _editProfile,
              ),
              _PlaceholderTab(
                character: _profile?.avatar ?? 'fox',
                title: 'Oyunlar',
                message: 'Sıradaki adımlarda oyun seçim ekranını yapacağız!',
              ),
              _PlaceholderTab(
                character: _profile?.avatar ?? 'fox',
                title: 'İlerlemem',
                message: 'Yıldızlar, rozetler ve kazanımlar burada yer alacak.',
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

/// 3. ANA SAYFA – sqflite'tan gelen gerçek profil, seçilen büyük maskot, günlük hedef ve menüler.
class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.profile,
    required this.onNavigateTab,
    required this.onEditProfile,
  });

  final UserProfile? profile;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onEditProfile;

  void _comingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.text,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            '$feature ekranını sıradaki adımda ekleyeceğiz!',
            style: AppTheme.font(size: 16, color: Colors.white),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final nickname = profile?.nickname ?? 'Minik Kaşif';
    final avatar = profile?.avatar ?? 'fox';
    final grade = profile?.grade ?? 1;
    final stars = profile?.stars ?? 0;

    return Column(
      children: [
        // 1) Sabit üst karşılama satırı (avatara dokununca Profil Düzenleme açılır)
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

        // 2) Gövde
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
            child: Column(
              children: [
                const WoodSign(
                  'Matematik\nMaceran Devam Ediyor!',
                  fontSize: 20,
                ),
                const SizedBox(height: 6),
                FoxMascot(
                  character: avatar,
                  size: 150,
                  pose: FoxPose.wave,
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(235),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.flag_rounded, color: AppColors.orange, size: 20),
                      const SizedBox(width: 6),
                      Text(
                        'Günlük Hedef: 0 / 3 oyun',
                        style: AppTheme.font(size: 15, weight: FontWeight.w700),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.star_outline_rounded, color: AppColors.locked, size: 20),
                      const Icon(Icons.star_outline_rounded, color: AppColors.locked, size: 20),
                      const Icon(Icons.star_outline_rounded, color: AppColors.locked, size: 20),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                BigButton(
                  label: 'Oyunlara Başla',
                  icon: Icons.sports_esports_rounded,
                  color: AppColors.orange,
                  height: 64,
                  fontSize: 22,
                  onTap: () => onNavigateTab(1),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.65,
                  children: [
                    PastelMenuCard(
                      title: 'Konularım',
                      icon: Icons.menu_book_rounded,
                      color: AppColors.purple,
                      onTap: () => _comingSoon(context, 'Matematik Temaları'),
                    ),
                    PastelMenuCard(
                      title: 'Başarılarım',
                      icon: Icons.emoji_events_rounded,
                      color: AppColors.green,
                      iconColor: AppColors.starDark,
                      onTap: () => onNavigateTab(2),
                    ),
                    PastelMenuCard(
                      title: 'İlerlemem',
                      icon: Icons.bar_chart_rounded,
                      color: AppColors.blue,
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
