import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/storage_service.dart';

part 'auth_event.dart';
part 'auth_state.dart';

// ─── Validation helpers ───────────────────────────────────────────────────────
final _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}$');

String? _validateEmail(String email) {
  if (email.isEmpty) return 'E-posta boş bırakılamaz';
  if (!_emailRegex.hasMatch(email)) return 'Geçerli bir e-posta adresi girin';
  return null;
}

String? _validatePassword(String password) {
  if (password.isEmpty) return 'Şifre boş bırakılamaz';
  if (password.length < 6) return 'Şifre en az 6 karakter olmalı';
  return null;
}

String? _validateName(String name) {
  if (name.trim().isEmpty) return 'Ad Soyad boş bırakılamaz';
  if (name.trim().length < 2) return 'Ad en az 2 karakter olmalı';
  return null;
}

// ─── AuthBloc ─────────────────────────────────────────────────────────────────

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final StorageService _storage;

  AuthBloc({required StorageService storage})
      : _storage = storage,
        super(const AuthState()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthGuestLoginRequested>(_onGuestLoginRequested);
    add(const AuthCheckRequested());
  }

  Future<void> _onGuestLoginRequested(
      AuthGuestLoginRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    await Future.delayed(const Duration(milliseconds: 600));
    await _storage.login('Misafir Kodlayıcı');
    emit(const AuthState(
      status: AuthStatus.authenticated,
      username: 'Misafir Kodlayıcı',
    ));
  }

  void _onCheckRequested(AuthCheckRequested event, Emitter<AuthState> emit) {
    if (_storage.isLoggedIn) {
      emit(AuthState(
        status: AuthStatus.authenticated,
        username: _storage.username,
      ));
    } else {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> _onLoginRequested(
      AuthLoginRequested event, Emitter<AuthState> emit) async {
    // Validation
    final emailError = _validateEmail(event.email);
    if (emailError != null) {
      emit(state.copyWith(
          status: AuthStatus.error, errorMessage: emailError));
      return;
    }
    final passwordError = _validatePassword(event.password);
    if (passwordError != null) {
      emit(state.copyWith(
          status: AuthStatus.error, errorMessage: passwordError));
      return;
    }

    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      // TODO: Gerçek backend ile değiştir (Firebase Auth vb.)
      // Şimdilik email'den kullanıcı adı çıkarıyoruz
      final username = event.email.split('@').first;
      await _storage.login(username);
      emit(AuthState(
        status: AuthStatus.authenticated,
        username: username,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AuthStatus.error,
        isLoading: false,
        errorMessage: 'Giriş yapılamadı. Lütfen tekrar deneyin.',
      ));
    }
  }

  Future<void> _onRegisterRequested(
      AuthRegisterRequested event, Emitter<AuthState> emit) async {
    // Validation
    final nameError = _validateName(event.name);
    if (nameError != null) {
      emit(state.copyWith(
          status: AuthStatus.error, errorMessage: nameError));
      return;
    }
    final emailError = _validateEmail(event.email);
    if (emailError != null) {
      emit(state.copyWith(
          status: AuthStatus.error, errorMessage: emailError));
      return;
    }
    final passwordError = _validatePassword(event.password);
    if (passwordError != null) {
      emit(state.copyWith(
          status: AuthStatus.error, errorMessage: passwordError));
      return;
    }

    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      // TODO: Gerçek backend ile değiştir
      await _storage.login(event.name.trim());
      emit(AuthState(
        status: AuthStatus.authenticated,
        username: event.name.trim(),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AuthStatus.error,
        isLoading: false,
        errorMessage: 'Kayıt oluşturulamadı. Lütfen tekrar deneyin.',
      ));
    }
  }

  Future<void> _onLogoutRequested(
      AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await _storage.logout();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }
}
