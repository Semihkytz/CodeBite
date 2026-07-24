import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/storage_service.dart';
import '../../lesson/data/lesson_data.dart';
import '../../lesson/models/chapter_model.dart';
import '../../lesson/models/question_model.dart';
import '../../lesson/models/user_stats.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final StorageService _storage;
  Timer? _heartTimer;

  HomeBloc({required StorageService storage})
      : _storage = storage,
        super(HomeState.loading()) {
    on<HomeLoaded>(_onLoaded);
    on<HeartTimerTick>(_onTick);
    on<LanguageTrackChanged>(_onTrackChanged);
    on<TrackToggled>(_onTrackToggled);
    add(const HomeLoaded());
  }

  void _onLoaded(HomeLoaded event, Emitter<HomeState> emit) {
    var stats = _storage.loadUserStats();
    stats = _applyHeartRegen(stats);
    _storage.saveUserStats(stats);

    // TRACK-RESET FIX:
    // Only compute the initial track from storage on the very first load
    // (when isLoading is true). On subsequent HomeLoaded calls (triggered
    // after a lesson finishes), preserve whatever track the user was on.
    final preserveTrack = !state.isLoading;
    LanguageTrack activeTrack;
    if (preserveTrack) {
      activeTrack = state.activeTrack;
    } else {
      final savedTrackIds = stats.activeTrackIds;
      activeTrack = savedTrackIds.isNotEmpty
          ? LanguageTrack.values.firstWhere(
              (t) => t.id == savedTrackIds.first,
              orElse: () => LanguageTrack.dart,
            )
          : LanguageTrack.dart;
    }

    emit(state.copyWith(
      userStats: stats,
      isLoading: false,
      isPremium: _storage.isPremium,
      activeTrack: activeTrack,
    ));
    _startHeartTimer(stats);
  }

  void _onTrackChanged(LanguageTrackChanged event, Emitter<HomeState> emit) {
    emit(state.copyWith(activeTrack: event.track));
  }

  void _onTrackToggled(TrackToggled event, Emitter<HomeState> emit) {
    final current = List<String>.from(state.userStats.activeTrackIds);
    final trackId = event.track.id;

    if (current.contains(trackId)) {
      // Remove — but keep at least one track active
      if (current.length > 1) {
        current.remove(trackId);
      }
    } else {
      // Add — check premium limit
      final isPremium = state.isPremium;
      if (!isPremium && current.length >= HomeState.freeTrackLimit) {
        // Cannot add — limit reached for free users
        return;
      }
      if (event.track.requiresPremium && !isPremium) {
        // Premium track, not premium user
        return;
      }
      current.add(trackId);
    }

    final newStats = state.userStats.copyWith(activeTrackIds: current);
    _storage.saveUserStats(newStats);

    // If removing the currently viewed track, switch to first active
    var newActiveTrack = state.activeTrack;
    if (!current.contains(state.activeTrack.id)) {
      newActiveTrack = LanguageTrack.values
          .firstWhere((t) => current.contains(t.id), orElse: () => LanguageTrack.dart);
    }

    emit(state.copyWith(userStats: newStats, activeTrack: newActiveTrack));
  }

  void _onTick(HeartTimerTick event, Emitter<HomeState> emit) {
    final updated = _applyHeartRegen(state.userStats);
    if (updated != state.userStats) {
      _storage.saveUserStats(updated);
    }
    emit(state.copyWith(userStats: updated));
    if (updated.hearts >= UserStats.maxHearts) {
      _heartTimer?.cancel();
      _heartTimer = null;
    }
  }

  void _startHeartTimer(UserStats stats) {
    // Bug fix: cancel existing timer before starting a new one
    _heartTimer?.cancel();
    _heartTimer = null;
    if (stats.hearts < UserStats.maxHearts) {
      _heartTimer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => add(const HeartTimerTick()),
      );
    }
  }

  UserStats _applyHeartRegen(UserStats stats) {
    if (stats.hearts >= UserStats.maxHearts) return stats;
    if (stats.nextHeartRegenTime == 0) return stats;

    final now = DateTime.now().millisecondsSinceEpoch;
    var hearts = stats.hearts;
    var nextRegen = stats.nextHeartRegenTime;

    while (hearts < UserStats.maxHearts && now >= nextRegen) {
      hearts++;
      nextRegen += UserStats.heartRegenMs;
    }

    return stats.copyWith(
      hearts: hearts,
      nextHeartRegenTime: hearts >= UserStats.maxHearts ? 0 : nextRegen,
    );
  }

  @override
  Future<void> close() {
    _heartTimer?.cancel();
    return super.close();
  }
}
