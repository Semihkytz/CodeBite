part of 'home_bloc.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class HomeLoaded extends HomeEvent {
  const HomeLoaded();
}

class HeartTimerTick extends HomeEvent {
  const HeartTimerTick();
}

class LanguageTrackChanged extends HomeEvent {
  final LanguageTrack track;
  const LanguageTrackChanged(this.track);

  @override
  List<Object?> get props => [track];
}

class TrackToggled extends HomeEvent {
  /// Track the user wants to add or remove from active tracks
  final LanguageTrack track;
  const TrackToggled(this.track);

  @override
  List<Object?> get props => [track];
}
