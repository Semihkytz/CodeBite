import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../premium/screens/premium_screen.dart';
import '../bloc/home_bloc.dart';

/// Dil seçim bottom sheet'i — 6 dil, premium kilitleri, aktif göstergesi
class LanguageSheet extends StatelessWidget {
  const LanguageSheet({super.key});

  static const _subtitles = {
    LanguageTrack.dart: 'Flutter & mobil geliştirme',
    LanguageTrack.python: 'Veri bilimi, yapay zeka',
    LanguageTrack.javascript: 'Web geliştirme, Node.js',
    LanguageTrack.kotlin: 'Android & JVM uygulamaları',
    LanguageTrack.swift: 'iOS & macOS geliştirme',
    LanguageTrack.sql: 'Veritabanı yönetimi',
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final freeCount = state.activeTracksFromStats.length;
        final atLimit = !state.isPremium && freeCount >= HomeState.freeTrackLimit;

        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Text(
                    'Dil Seç',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  if (!state.isPremium) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFF6C63FF).withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        '$freeCount/${HomeState.freeTrackLimit} Aktif',
                        style: const TextStyle(
                          color: Color(0xFF6C63FF),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (!state.isPremium) ...[
                const SizedBox(height: 8),
                Text(
                  'Ücretsiz planda en fazla ${HomeState.freeTrackLimit} dil aktif olabilir.',
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
              const SizedBox(height: 16),

              // Grid of language cards
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 2.2,
                ),
                itemCount: LanguageTrack.values.length,
                itemBuilder: (context, i) {
                  final track = LanguageTrack.values[i];
                  final isViewing = state.activeTrack == track;
                  final isTrackActive = state.isTrackActive(track);
                  final isPremiumLocked =
                      track.requiresPremium && !state.isPremium;
                  final isAddLimitHit =
                      atLimit && !isTrackActive && !isPremiumLocked;

                  return _LanguageCard(
                    track: track,
                    subtitle: _subtitles[track] ?? '',
                    isViewing: isViewing,
                    isTrackActive: isTrackActive,
                    isPremiumLocked: isPremiumLocked,
                    isAddLimitHit: isAddLimitHit,
                    onTap: () {
                      if (isPremiumLocked) {
                        Navigator.of(context).pop();
                        _openPremium(context);
                        return;
                      }
                      context
                          .read<HomeBloc>()
                          .add(LanguageTrackChanged(track));
                      Navigator.of(context).pop();
                    },
                  );
                },
              ),

              if (!state.isPremium) ...[
                const SizedBox(height: 16),
                _PremiumBanner(onTap: () {
                  Navigator.of(context).pop();
                  _openPremium(context);
                }),
              ],
            ],
          ),
        );
      },
    );
  }

  void _openPremium(BuildContext context) {
    final storage = context.read<StorageService>();
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PremiumScreen(storage: storage),
    ));
  }
}

class _LanguageCard extends StatelessWidget {
  final LanguageTrack track;
  final String subtitle;
  final bool isViewing;
  final bool isTrackActive;
  final bool isPremiumLocked;
  final bool isAddLimitHit;
  final VoidCallback onTap;

  const _LanguageCard({
    required this.track,
    required this.subtitle,
    required this.isViewing,
    required this.isTrackActive,
    required this.isPremiumLocked,
    required this.isAddLimitHit,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color borderColor;
    Color bgColor;

    if (isViewing) {
      borderColor = AppColors.primary;
      bgColor = AppColors.primary.withValues(alpha: 0.15);
    } else if (isPremiumLocked) {
      borderColor = const Color(0xFFFFD700).withValues(alpha: 0.4);
      bgColor = const Color(0xFFFFD700).withValues(alpha: 0.05);
    } else if (isAddLimitHit) {
      borderColor = AppColors.border;
      bgColor = AppColors.surface.withValues(alpha: 0.5);
    } else {
      borderColor = AppColors.border;
      bgColor = AppColors.surface;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: isViewing ? 1.5 : 1),
        ),
        child: Row(
          children: [
            Text(track.emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    track.displayName,
                    style: TextStyle(
                      color: isAddLimitHit
                          ? Colors.white38
                          : Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white38,
                      fontSize: 10,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isPremiumLocked)
              const Icon(Icons.workspace_premium_rounded,
                  color: Color(0xFFFFD700), size: 14)
            else if (isViewing)
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.primary, size: 14),
          ],
        ),
      ),
    );
  }
}

class _PremiumBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _PremiumBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6C63FF), Color(0xFFAB47BC)],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          children: [
            Icon(Icons.workspace_premium_rounded,
                color: Colors.white, size: 18),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Premium\'a Geç',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Sınırsız dil, tüm chapter\'lar',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white70, size: 14),
          ],
        ),
      ),
    );
  }
}
