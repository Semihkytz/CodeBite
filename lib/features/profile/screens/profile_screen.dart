import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/storage_service.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../lesson/models/user_stats.dart';
import '../../premium/screens/premium_screen.dart';
import 'stats_screen.dart';
import '../bloc/profile_bloc.dart';

class ProfileScreen extends StatelessWidget {
  final ProfileBloc profileBloc;

  const ProfileScreen({
    super.key,
    required this.profileBloc,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: profileBloc,
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Scaffold(
            backgroundColor: Color(0xFF12121F),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
            ),
          );
        }
        return Scaffold(
          backgroundColor: const Color(0xFF12121F),
          body: Column(
            children: [
              _ProfileHeader(state: state),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!state.isPremium) ...[
                        const _PremiumUpsellBanner(),
                        const SizedBox(height: 20),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const _SectionTitle(title: 'İstatistikler'),
                          GestureDetector(
                            onTap: () {
                              final storage = context.read<StorageService>();
                              Navigator.of(context).push(PageRouteBuilder(
                                pageBuilder: (ctx, anim, _) => StatsScreen(
                                  userStats: state.userStats,
                                  storage: storage,
                                  isPremium: state.isPremium,
                                ),
                                transitionsBuilder: (ctx, anim, _, child) =>
                                    FadeTransition(opacity: anim, child: child),
                                transitionDuration: const Duration(milliseconds: 300),
                              ));
                            },
                            child: const Row(
                              children: [
                                Text(
                                  'Detaylı İlerleme',
                                  style: TextStyle(
                                    color: Color(0xFF6C63FF),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(Icons.arrow_forward_ios_rounded,
                                    color: Color(0xFF6C63FF), size: 12),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _StatsGrid(state: state),
                      const SizedBox(height: 24),
                      const _SectionTitle(title: 'Başarılar'),
                      const SizedBox(height: 12),
                      _AchievementsGrid(state: state),
                      const SizedBox(height: 24),
                      const _SectionTitle(title: 'Ayarlar'),
                      const SizedBox(height: 12),
                      const _SettingsCard(),
                      const SizedBox(height: 32),
                      const _LogoutButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _ProfileHeader extends StatelessWidget {
  final ProfileState state;

  const _ProfileHeader({required this.state});

  @override
  Widget build(BuildContext context) {
    final initials = state.username.isNotEmpty
        ? state.username.substring(0, 1).toUpperCase()
        : '?';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A2E),
        border: Border(
          bottom: BorderSide(color: Color(0xFF2A2A4E), width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                const Text(
                  'Profil',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (state.isPremium)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('✨', style: TextStyle(fontSize: 11)),
                        SizedBox(width: 4),
                        Text(
                          'PRO',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF4A3FCC)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withValues(alpha: 0.4),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              state.username.isEmpty ? 'Kullanıcı' : state.username,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: state.tierColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: state.tierColor.withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.tierEmoji,
                      style: const TextStyle(fontSize: 13)),
                  const SizedBox(width: 6),
                  Text(
                    state.tierName,
                    style: TextStyle(
                      color: state.tierColor,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Premium Upsell Banner ────────────────────────────────────────────────────

class _PremiumUpsellBanner extends StatelessWidget {
  const _PremiumUpsellBanner();

  @override
  Widget build(BuildContext context) {
    final storage = context.read<StorageService>();
    return GestureDetector(
      onTap: () {
        Navigator.of(context)
            .push(PageRouteBuilder(
              pageBuilder: (ctx, anim, _) =>
                  PremiumScreen(storage: storage),
              transitionsBuilder: (ctx, anim, _, child) =>
                  FadeTransition(opacity: anim, child: child),
              transitionDuration: const Duration(milliseconds: 300),
            ))
            .then((_) {
          if (context.mounted) {
            context.read<ProfileBloc>().add(const ProfileLoaded());
          }
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF1A1535),
              const Color(0xFF1A1A2E),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: const Color(0xFFFFD700).withValues(alpha: 0.35)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD700).withValues(alpha: 0.06),
              blurRadius: 16,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          children: [
            const Text('✨', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CodeBite Pro\'ya Geç',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tüm bölümleri aç. 7 gün ücretsiz dene.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.45),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Keşfet',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Stats Grid ───────────────────────────────────────────────────────────────

class _StatsGrid extends StatelessWidget {
  final ProfileState state;

  const _StatsGrid({required this.state});

  @override
  Widget build(BuildContext context) {
    final items = [
      _StatData(
        label: 'Toplam XP',
        value: '${state.userStats.totalXp}',
        icon: '🔥',
        color: const Color(0xFFFF9800),
      ),
      _StatData(
        label: 'Mevcut Can',
        value: '${state.userStats.hearts}/${UserStats.maxHearts}',
        icon: '❤️',
        color: const Color(0xFFFF6B6B),
      ),
      _StatData(
        label: 'Biten Dersler',
        value: '${state.userStats.completedLessonIds.length}',
        icon: '🎓',
        color: const Color(0xFF58CC02),
      ),
      _StatData(
        label: 'Günlük Seri',
        value: '${state.userStats.streak} gün',
        icon: '⚡',
        color: const Color(0xFF00BCD4),
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.05,
      children: items.map((d) => _StatCard(data: d)).toList(),
    );
  }
}

class _StatData {
  final String label;
  final String value;
  final String icon;
  final Color color;

  const _StatData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}

class _StatCard extends StatelessWidget {
  final _StatData data;

  const _StatCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: data.color.withValues(alpha: 0.18), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: data.color.withValues(alpha: 0.06),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(data.icon, style: const TextStyle(fontSize: 24)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  data.value,
                  style: TextStyle(
                    color: data.color,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    height: 1.0,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                data.label,
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Section Title ────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

// ─── Achievements Grid ────────────────────────────────────────────────────────

class _AchievementsGrid extends StatelessWidget {
  final ProfileState state;

  const _AchievementsGrid({required this.state});

  @override
  Widget build(BuildContext context) {
    final achievements = state.achievements;
    return Column(
      children: [
        Row(
          children: [
            Text(
              '${state.unlockedCount}/${achievements.length} kazanıldı',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: achievements.isEmpty
                      ? 0
                      : state.unlockedCount / achievements.length,
                  minHeight: 5,
                  backgroundColor: const Color(0xFF2A2A3E),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFFFFD700)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.75,
          children: achievements
              .map((a) => _AchievementBadge(achievement: a))
              .toList(),
        ),
      ],
    );
  }
}

class _AchievementBadge extends StatelessWidget {
  final Achievement achievement;

  const _AchievementBadge({required this.achievement});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: achievement.unlocked ? 1.0 : 0.3,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: achievement.unlocked
                  ? const Color(0xFFFFD700).withValues(alpha: 0.12)
                  : const Color(0xFF2A2A3E),
              shape: BoxShape.circle,
              border: Border.all(
                color: achievement.unlocked
                    ? const Color(0xFFFFD700).withValues(alpha: 0.4)
                    : const Color(0xFF3A3A5C),
                width: 1.5,
              ),
              boxShadow: achievement.unlocked
                  ? [
                      BoxShadow(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.2),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ]
                  : [],
            ),
            child: Center(
              child: Text(
                achievement.emoji,
                style: const TextStyle(fontSize: 22),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            achievement.title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: achievement.unlocked ? Colors.white70 : Colors.white24,
              fontSize: 9,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Settings Section ─────────────────────────────────────────────────────────

class _SettingsCard extends StatefulWidget {
  const _SettingsCard();

  @override
  State<_SettingsCard> createState() => _SettingsCardState();
}

class _SettingsCardState extends State<_SettingsCard> {
  late bool _soundEnabled;

  @override
  void initState() {
    super.initState();
    final storage = context.read<StorageService>();
    _soundEnabled = storage.soundEnabled;
  }

  @override
  Widget build(BuildContext context) {
    final storage = context.read<StorageService>();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A2A4E)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.volume_up_rounded,
                  color: Color(0xFF6C63FF), size: 20),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ses Efektleri',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                    SizedBox(height: 2),
                    Text('Doğru/yanlış sesli geri bildirim',
                        style: TextStyle(color: Colors.white38, fontSize: 11)),
                  ],
                ),
              ),
              Switch(
                value: _soundEnabled,
                onChanged: (val) async {
                  await storage.setSoundEnabled(val);
                  setState(() => _soundEnabled = val);
                },
              ),
            ],
          ),
          const Divider(color: Color(0xFF2A2A4E), height: 20),
          Row(
            children: [
              const Icon(Icons.notifications_active_rounded,
                  color: Color(0xFFFF9800), size: 20),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Günlük Ders Hatırlatıcısı',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                    SizedBox(height: 2),
                    Text('Her gün 20:00\'da seri koruma bildirimi',
                        style: TextStyle(color: Colors.white38, fontSize: 11)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF58CC02).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Aktif',
                    style: TextStyle(
                        color: Color(0xFF58CC02),
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Logout Button ────────────────────────────────────────────────────────────

class _LogoutButton extends StatelessWidget {
  const _LogoutButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          context.read<AuthBloc>().add(const AuthLogoutRequested()),
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
              color: const Color(0xFFFF6B6B).withValues(alpha: 0.35)),
        ),
        alignment: Alignment.center,
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.logout_rounded,
                color: Color(0xFFFF6B6B), size: 18),
            SizedBox(width: 8),
            Text(
              'Çıkış Yap',
              style: TextStyle(
                color: Color(0xFFFF6B6B),
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
