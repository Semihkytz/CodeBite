import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/storage_service.dart';
import '../../lesson/models/user_stats.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final StorageService _storage;

  ProfileBloc({required StorageService storage})
      : _storage = storage,
        super(ProfileState.loading()) {
    on<ProfileLoaded>(_onLoaded);
    add(const ProfileLoaded());
  }

  void _onLoaded(ProfileLoaded event, Emitter<ProfileState> emit) {
    final stats = _storage.loadUserStats();
    emit(ProfileState(
      userStats: stats,
      username: _storage.username,
      isPremium: _storage.isPremium,
    ));
  }
}
