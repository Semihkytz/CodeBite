import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/storage_service.dart';
import '../../duel/screens/duel_screen.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = context.read<StorageService>();
    final userXp = storage.loadUserStats().totalXp;
    final username = storage.username;
    final entries = _buildEntries(userXp, username);

    return Scaffold(
      backgroundColor: const Color(0xFF12121F),
      body: Column(
        children: [
          const _LeaderboardHeader(),
          // ⚔️ Duel Mode Action Card
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(PageRouteBuilder(
                  pageBuilder: (ctx, anim, _) =>
                      DuelScreen(storage: storage),
                  transitionsBuilder: (ctx, anim, _, child) =>
                      FadeTransition(opacity: anim, child: child),
                  transitionDuration: const Duration(milliseconds: 300),
                ));
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF9800), Color(0xFFFF5722)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF9800).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Text('⚔️', style: TextStyle(fontSize: 26)),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hızlı Kod Düellosu!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            '5 soruda zamana karşı yarış, XP kazan!',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.play_arrow_rounded,
                        color: Colors.white, size: 24),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              itemCount: entries.length,
              itemBuilder: (context, index) =>
                  _LeaderRow(entry: entries[index]),
            ),
          ),
        ],
      ),
    );
  }

  List<_LeaderEntry> _buildEntries(int userXp, String username) {
    final mockPlayers = [
      _LeaderEntry(rank: 0, name: 'AliCode', xp: 2450, isCurrentUser: false),
      _LeaderEntry(rank: 0, name: 'DevMaster', xp: 1980, isCurrentUser: false),
      _LeaderEntry(rank: 0, name: 'ByteKing', xp: 1750, isCurrentUser: false),
      _LeaderEntry(rank: 0, name: 'PixelPro', xp: 1100, isCurrentUser: false),
      _LeaderEntry(rank: 0, name: 'CodeNinja', xp: 890, isCurrentUser: false),
      _LeaderEntry(rank: 0, name: 'ScriptStar', xp: 720, isCurrentUser: false),
      _LeaderEntry(rank: 0, name: 'BitWizard', xp: 540, isCurrentUser: false),
    ];

    final userEntry = _LeaderEntry(
        rank: 0,
        name: username.isEmpty ? 'Sen' : username,
        xp: userXp,
        isCurrentUser: true);

    final all = [...mockPlayers, userEntry]
      ..sort((a, b) => b.xp.compareTo(a.xp));

    return all
        .asMap()
        .entries
        .map((e) => _LeaderEntry(
              rank: e.key + 1,
              name: e.value.name,
              xp: e.value.xp,
              isCurrentUser: e.value.isCurrentUser,
            ))
        .toList();
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _LeaderboardHeader extends StatelessWidget {
  const _LeaderboardHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A2E),
        border: Border(
          bottom: BorderSide(color: Color(0xFF2A2A4E), width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Haftalık Lig',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Bu haftanın en iyi kodlayıcıları',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Entry Model ──────────────────────────────────────────────────────────────

class _LeaderEntry {
  final int rank;
  final String name;
  final int xp;
  final bool isCurrentUser;

  const _LeaderEntry({
    required this.rank,
    required this.name,
    required this.xp,
    required this.isCurrentUser,
  });
}

// ─── Row ──────────────────────────────────────────────────────────────────────

class _LeaderRow extends StatelessWidget {
  final _LeaderEntry entry;

  const _LeaderRow({required this.entry});

  Color get _rankColor {
    switch (entry.rank) {
      case 1:
        return const Color(0xFFFFD700);
      case 2:
        return const Color(0xFFC0C0C0);
      case 3:
        return const Color(0xFFCD7F32);
      default:
        return Colors.white38;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: entry.isCurrentUser
            ? const Color(0xFF6C63FF).withValues(alpha: 0.1)
            : const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: entry.isCurrentUser
              ? const Color(0xFF6C63FF).withValues(alpha: 0.4)
              : const Color(0xFF2A2A4E),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: entry.rank <= 3
                ? Text(
                    entry.rank == 1
                        ? '🥇'
                        : entry.rank == 2
                            ? '🥈'
                            : '🥉',
                    style: const TextStyle(fontSize: 20),
                    textAlign: TextAlign.center,
                  )
                : Text(
                    '${entry.rank}',
                    style: TextStyle(
                      color: _rankColor,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: entry.isCurrentUser
                  ? const Color(0xFF6C63FF).withValues(alpha: 0.2)
                  : const Color(0xFF2A2A4E),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                entry.name.isNotEmpty
                    ? entry.name.substring(0, 1).toUpperCase()
                    : '?',
                style: TextStyle(
                  color: entry.isCurrentUser
                      ? const Color(0xFF6C63FF)
                      : Colors.white54,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  entry.name,
                  style: TextStyle(
                    color: entry.isCurrentUser ? Colors.white : Colors.white70,
                    fontSize: 14,
                    fontWeight: entry.isCurrentUser
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (entry.isCurrentUser)
                  const Text(
                    'Senin sıran',
                    style: TextStyle(
                      color: Color(0xFF6C63FF),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color:
                  const Color(0xFFFF9800).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color:
                      const Color(0xFFFF9800).withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.local_fire_department_rounded,
                    color: Color(0xFFFF9800), size: 13),
                const SizedBox(width: 4),
                Text(
                  '${entry.xp} XP',
                  style: const TextStyle(
                    color: Color(0xFFFF9800),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
