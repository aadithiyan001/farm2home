import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:farmflow/main.dart';
import 'package:farmflow/models/auth_model.dart';
import 'package:farmflow/screens/auth_screen.dart';
import 'package:farmflow/screens/customer_home_screen.dart';
import 'package:farmflow/screens/farmer_home_screen.dart';
import 'package:farmflow/screens/main_shell_screen.dart';
import 'package:farmflow/state/app_state.dart';
import 'package:farmflow/theme/app_theme.dart';
import 'package:farmflow/widgets/demo_mode_widgets.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('First launch shows SplashScreen then AuthScreen (never skips login)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(FarmFlowApp(initialPrefs: prefs));

    // Advance past the 1450ms splash animation + 480ms fade transition
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 600));

    // Verify AuthScreen appears with cinematic branding & NO phone/OTP fields
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.byType(MainShellScreen), findsNothing);
    expect(find.text('Farm2Home'), findsWidgets);
    expect(find.text('From Fertile Soil Direct to Every Home'), findsOneWidget);
    expect(find.text('Farmer Demo'), findsOneWidget);
    expect(find.text('Customer Demo'), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('Farmer Demo login, Customer Demo login, Guest prompt, and Logout lifecycle', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final prefs = await SharedPreferences.getInstance();
    final state = FarmFlowState(prefs);
    expect(state.hasValidSession, isFalse);

    await tester.pumpWidget(
      FarmFlowProvider(
        state: state,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const AuthScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1000));

    // 1. Enter Farmer Demo
    await tester.tap(find.text('Farmer Demo'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 300));

    expect(state.isAuthenticated, isTrue);
    expect(state.isDemoMode, isTrue);
    expect(state.activeRole, UserRole.farmer);
    expect(find.byType(FarmerHomeScreen), findsOneWidget);
    expect(find.byType(DemoModeBanner), findsOneWidget);

    // 2. Logout from Farmer Demo using banner Switch / logout helper
    await state.logout();
    await tester.pump();
    expect(state.hasValidSession, isFalse);
    expect(state.isDemoMode, isFalse);
    expect(state.activeRole, isNull);

    // Verify restart after logout does NOT restore previous demo session
    final restartedPrefs = await SharedPreferences.getInstance();
    final restartedState = FarmFlowState(restartedPrefs);
    expect(restartedState.hasValidSession, isFalse);
    expect(restartedState.activeRole, isNull);

    // 3. Enter Customer Demo
    await state.enterDemoMode(UserRole.customer);
    await tester.pump();
    expect(state.isCustomer, isTrue);
    expect(state.hasValidSession, isTrue);

    await tester.pumpWidget(
      FarmFlowProvider(
        state: state,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MainShellScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CustomerHomeScreen), findsOneWidget);
    expect(find.text('My Sample Orders'), findsOneWidget);

    // 4. Logout & enter Guest Mode -> restricted action prompts login
    await state.logout();
    await state.enterDemoMode(UserRole.guest);
    await tester.pumpWidget(
      FarmFlowProvider(
        state: state,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MainShellScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(state.isGuest, isTrue);
    expect(find.text('My Sample Orders'), findsNothing);
    expect(find.text('Guest Mode • Public browse only'), findsOneWidget);
  });

  testWidgets('Legacy auth_phone key in SharedPreferences never skips login', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'auth_phone': '+919000000000',
      'auth_logged_in': true,
    });
    final prefs = await SharedPreferences.getInstance();
    final state = FarmFlowState(prefs);
    expect(state.hasValidSession, isFalse);
    expect(state.activeRole, isNull);
  });

  testWidgets('Farm2Home authenticated master flow test', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final state = FarmFlowState();

    // Build authenticated shell
    await tester.pumpWidget(
      FarmFlowProvider(
        state: state,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MainShellScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify MainShellScreen: Farm2Home branding, farmer greeting
    expect(find.text('Farm2Home'), findsWidgets);
    expect(find.text('Vanakkam, ${state.currentUser.name}'), findsOneWidget);

    // Test Language Toggle to Tamil
    state.toggleLanguage();
    await tester.pumpAndSettle();

    expect(find.text('வணக்கம், ${state.currentUser.nameTa}'), findsOneWidget);

    // Toggle back to English
    state.toggleLanguage();
    await tester.pumpAndSettle();

    expect(find.text('Vanakkam, ${state.currentUser.name}'), findsOneWidget);
  });
}
