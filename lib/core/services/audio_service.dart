import 'package:flutter/services.dart';
import 'storage_service.dart';

class AudioService {
  final StorageService _storage;

  AudioService(this._storage);

  void playCorrectSound() {
    if (!_storage.soundEnabled) return;
    HapticFeedback.mediumImpact();
    SystemSound.play(SystemSoundType.click);
  }

  void playIncorrectSound() {
    if (!_storage.soundEnabled) return;
    HapticFeedback.heavyImpact();
    Future.delayed(
      const Duration(milliseconds: 150),
      HapticFeedback.heavyImpact,
    );
  }

  void playVictorySound() {
    if (!_storage.soundEnabled) return;
    HapticFeedback.lightImpact();
    SystemSound.play(SystemSoundType.click);
    Future.delayed(const Duration(milliseconds: 200), () {
      HapticFeedback.mediumImpact();
    });
  }

  void playTapSound() {
    if (!_storage.soundEnabled) return;
    HapticFeedback.selectionClick();
  }
}
