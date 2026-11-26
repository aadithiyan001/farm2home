import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/main_shell_screen.dart';
import 'screens/hub_dashboard_screen.dart';
import 'screens/routes_screen.dart';
import 'screens/share_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/auth_screen.dart';
import 'services/notification_service.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with existing project configuration
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('[Farm2Home] Firebase initialization info: $e');
  }

  // Initialize Android Notification Channel, permissions, and FCM
  try {
    await NotificationService.instance.initialize();
  } catch (e) {
    debugPrint('[Farm2Home] NotificationService initialization info: $e');
  }

  // Pre-load SharedPreferences so theme and language are restored instantly on restart
  final prefs = await SharedPreferences.getInstance();

  runApp(FarmFlowApp(initialPrefs: prefs));
}

class FarmFlowApp extends StatefulWidget {
  final SharedPreferences? initialPrefs;

  const FarmFlowApp({super.key, this.initialPrefs});

  @override
  State<FarmFlowApp> createState() => _FarmFlowAppState();
}

class _FarmFlowAppState extends State<FarmFlowApp> {
  late final FarmFlowState _appState;

  @override
  void initState() {
    super.initState();
    _appState = FarmFlowState(widget.initialPrefs);
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FarmFlowProvider(
      state: _appState,
      child: ListenableBuilder(
        listenable: _appState,
        builder: (context, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            navigatorKey: NotificationService.navigatorKey,
            title: 'Farm2Home',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: _appState.themeMode,
            // Initial launch splash: plays startup animation then routes to AuthScreen / MainShell
            home: const SplashScreen(),
            routes: {
              '/splash': (_) => const SplashScreen(),
              '/home': (_) => const MainShellScreen(),
              '/hub': (_) => const HubDashboardScreen(),
              '/routes': (_) => const RoutesScreen(),
              '/share': (_) => const ShareScreen(),
              '/share_gate': (_) => const ShareScreen(),
              '/share-gate': (_) => const ShareScreen(),
              '/auth': (_) => const AuthScreen(),
              '/login': (_) => const AuthScreen(),
            },
          );
        },
      ),
    );
  }
}

/// Dynamic Authentication Gate
/// If user is not authenticated -> shows AuthScreen
/// If user is already authenticated -> opens MainShellScreen directly
/// Listens to real-time FirebaseAuth state changes
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    if (Firebase.apps.isEmpty) {
      return const AuthScreen();
    }

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppTheme.lightBg,
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.lightPrimary),
              ),
            ),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          return const MainShellScreen();
        }

        return const AuthScreen();
      },
    );
  }
}
