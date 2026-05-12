// lib/app.dart

import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/auth/presentation/screens/forgot_password_screen.dart';
import 'features/shared/presentation/screens/main_shell.dart';

class MedApp extends StatefulWidget {
  const MedApp({super.key});

  @override
  State<MedApp> createState() => _MedAppState();
}

class _MedAppState extends State<MedApp> {
  final _repo = AuthRepository();
  _AppState _state = _AppState.loading;
  String _role = '';

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final loggedIn = await _repo.isLoggedIn();
    if (!mounted) return;

    if (loggedIn) {
      final role = await _repo.getRole();
      setState(() {
        _role = role ?? '';
        _state = _AppState.authenticated;
      });
    } else {
      setState(() => _state = _AppState.unauthenticated);
    }
  }

  Future<void> _onLoginSuccess() async {
    final role = await _repo.getRole();
    if (mounted) {
      setState(() {
        _role = role ?? '';
        _state = _AppState.authenticated;
      });
    }
  }

  void _onLogout() {
    setState(() {
      _role = '';
      _state = _AppState.unauthenticated;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedApp',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: _buildHome(),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/register':
            return MaterialPageRoute(
              builder: (_) => RegisterScreen(onRegisterSuccess: _onLoginSuccess),
            );
          case '/forgot-password':
            return MaterialPageRoute(
              builder: (_) => const ForgotPasswordScreen(),
            );
          default:
            return null;
        }
      },
    );
  }

  Widget _buildHome() {
    switch (_state) {
      case _AppState.loading:
        return const _SplashScreen();
      case _AppState.unauthenticated:
        return LoginScreen(onLoginSuccess: _onLoginSuccess);
      case _AppState.authenticated:
        return MainShell(role: _role, onLogout: _onLogout);
    }
  }
}

enum _AppState { loading, unauthenticated, authenticated }

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.local_hospital_rounded, color: Colors.white, size: 48),
            ),
            const SizedBox(height: 24),
            const Text(
              'MedApp',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Healthcare Management',
              style: TextStyle(color: Colors.white54, fontSize: 15),
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(color: AppColors.accent, strokeWidth: 2),
          ],
        ),
      ),
    );
  }
}
