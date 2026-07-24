import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'core/services/notification_service.dart';
import 'core/services/purchase_service.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/screens/auth_screen.dart';
import 'features/navigation/screens/main_navigation_screen.dart';
import 'features/splash/screens/splash_screen.dart';

void main() async {
  // Native splash'ı uygulama hazır olana kadar tut
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  final storage = await StorageService.create();

  // Bildirim servisini başlat
  final notifications = NotificationService(storage);
  await notifications.initialize();

  // Satın alma servisini başlat
  final purchases = PurchaseService(storage);
  await purchases.initialize();

  // Uygulama yüklendi — native splash'ı kaldır
  FlutterNativeSplash.remove();

  runApp(CodeBiteApp(
    storage: storage,
    notifications: notifications,
    purchases: purchases,
  ));
}

class CodeBiteApp extends StatelessWidget {
  final StorageService storage;
  final NotificationService notifications;
  final PurchaseService purchases;

  const CodeBiteApp({
    super.key,
    required this.storage,
    required this.notifications,
    required this.purchases,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<StorageService>.value(value: storage),
        RepositoryProvider<NotificationService>.value(value: notifications),
        RepositoryProvider<PurchaseService>.value(value: purchases),
      ],
      child: BlocProvider(
        create: (_) => AuthBloc(storage: storage),
        child: MaterialApp(
          title: 'CodeBite',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          home: const AnimatedSplashScreen(
            nextScreen: _RootNavigator(),
          ),
        ),
      ),
    );
  }
}

class _RootNavigator extends StatelessWidget {
  const _RootNavigator();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state.status == AuthStatus.unknown) {
          return const Scaffold(
            backgroundColor: Color(0xFF12121F),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
            ),
          );
        }
        if (state.isAuthenticated) {
          return const MainNavigationScreen();
        }
        return const AuthScreen();
      },
    );
  }
}
