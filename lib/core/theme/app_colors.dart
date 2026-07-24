import 'package:flutter/material.dart';

/// Uygulamanın merkezi renk paleti.
/// Hard-coded `Color(0xFF...)` kullanmak yerine bu sınıfı kullan.
abstract class AppColors {
  // ─── Ana Renkler ──────────────────────────────────────────────────────────
  static const primary = Color(0xFF6C63FF);
  static const primaryDark = Color(0xFF4A3FCC);

  // ─── Arka Plan Katmanları ─────────────────────────────────────────────────
  static const background = Color(0xFF12121F); // Scaffold arkaplanı
  static const surface = Color(0xFF1E1E2E);    // Kart / input arkaplanı
  static const surfaceAlt = Color(0xFF1A1A2E); // TopBar / BottomNav

  // ─── Border ───────────────────────────────────────────────────────────────
  static const border = Color(0xFF3A3A5C);
  static const borderLight = Color(0xFF2A2A4E);
  static const surfaceVariant = Color(0xFF2A2A3E);

  // ─── Durum Renkleri ───────────────────────────────────────────────────────
  static const success = Color(0xFF58CC02);
  static const successDark = Color(0xFF1B5E20);
  static const error = Color(0xFFE53935);
  static const errorLight = Color(0xFFFF6B6B);

  // ─── Oyun Mekanikleri ────────────────────────────────────────────────────
  static const hearts = Color(0xFFFF6B6B);
  static const xp = Color(0xFFFF9800);
  static const gold = Color(0xFFFFD700);
  static const goldDark = Color(0xFFFF9800);

  // ─── Metin ───────────────────────────────────────────────────────────────
  static const textPrimary = Colors.white;
  static const textSecondary = Colors.white70;
  static const textHint = Colors.white38;
  static const textDisabled = Colors.white24;

  // ─── Yardımcı ─────────────────────────────────────────────────────────────
  static const secondary = Color(0xFF00BCD4);
}
