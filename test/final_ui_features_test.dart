import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:farmflow/state/app_state.dart';
import 'package:farmflow/theme/app_theme.dart';
import 'package:farmflow/widgets/farm2home_drawer.dart';
import 'package:farmflow/screens/procurement_tracking_screen.dart';
import 'package:farmflow/screens/maps_tracking_screen.dart';
import 'package:farmflow/screens/select_crop_screen.dart';
import 'package:farmflow/screens/select_vehicle_screen.dart';

void main() {
  group('Farm2Home Final UI & Feature Integration Tests', () {
    testWidgets('Farm2HomeAppDrawer renders categorized sections and routes', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final state = FarmFlowState();

      await tester.pumpWidget(
        FarmFlowProvider(
          state: state,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              drawer: Farm2HomeAppDrawer(activeRoute: 'Home'),
              body: Center(child: Text('Body')),
            ),
          ),
        ),
      );

      // Open Drawer
      final scaffoldState = tester.state<ScaffoldState>(find.byType(Scaffold));
      scaffoldState.openDrawer();
      await tester.pumpAndSettle();

      // Verify Drawer branding and sections
      expect(find.text('Farm2Home'), findsWidgets);
      expect(find.text('From Farm to Future'), findsOneWidget);
      expect(find.text('FARM'), findsOneWidget);
      expect(find.text('MARKET'), findsOneWidget);
      expect(find.text('PROCUREMENT'), findsOneWidget);
      expect(find.text('TRANSPORT'), findsOneWidget);
    });

    testWidgets('ProcurementTrackingScreen renders 9 stages and detail cards', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final state = FarmFlowState();

      await tester.pumpWidget(
        FarmFlowProvider(
          state: state,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ProcurementTrackingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify digital gate pass & token
      expect(find.text('Procurement Tracking'), findsOneWidget);
      expect(find.text('ALLOCATED TOKEN NUMBER'), findsOneWidget);
      expect(find.text('Procurement Milestones (9 Stages)'), findsOneWidget);

      // Verify stages
      expect(find.text('Booking Confirmed'), findsOneWidget);
      expect(find.text('Gate Entry'), findsOneWidget);
      expect(find.text('Payment Completed'), findsOneWidget);
    });

    testWidgets('MapsTrackingScreen renders full Tamil Nadu interactive map & category filters', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final state = FarmFlowState();

      await tester.pumpWidget(
        FarmFlowProvider(
          state: state,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MapsTrackingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify title, search bar and category filters
      expect(find.text('All-India & Tamil Nadu Agri Map'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('🟢 Hubs'), findsOneWidget);
      expect(find.text('🟠 Mandis'), findsOneWidget);
      expect(find.text('🔵 Transport'), findsOneWidget);

      // Verify FlutterMap is present
      expect(find.byType(FlutterMap), findsOneWidget);
    });

    testWidgets('SelectCropScreen renders 12 crops photographic grid', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final state = FarmFlowState();

      await tester.pumpWidget(
        FarmFlowProvider(
          state: state,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SelectCropScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Select Crop'), findsOneWidget);
      expect(find.text('Paddy / Rice'), findsOneWidget);
      expect(find.text('Sugarcane'), findsOneWidget);
      expect(find.text('Turmeric'), findsOneWidget);
      expect(find.text('Tomato'), findsOneWidget);
      expect(find.text('Onion'), findsOneWidget);
      expect(find.text('Groundnut / Peanut'), findsOneWidget);
    });

    testWidgets('SelectVehicleScreen renders 6 commercial vehicles with capacity badges', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final state = FarmFlowState();

      await tester.pumpWidget(
        FarmFlowProvider(
          state: state,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SelectVehicleScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Select Transport Vehicle'), findsOneWidget);
      expect(find.text('Mini Truck (Tata Ace)'), findsOneWidget);
      expect(find.text('Pickup Truck (Bolero Maxi)'), findsOneWidget);
      expect(find.text('Tractor + Trailer'), findsOneWidget);
      expect(find.text('Up to 750 kg'), findsOneWidget);
      expect(find.text('Up to 1,500 kg'), findsOneWidget);
    });
  });
}
