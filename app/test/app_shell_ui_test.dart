import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geopulse/theme/app_colors.dart';
import 'package:geopulse/widgets/app_scaffold.dart';
import 'package:geopulse/widgets/bottom_nav.dart';
import 'package:geopulse/widgets/sensor_chart.dart';

void main() {
  testWidgets('shared shell shows labeled tabs and keeps body above nav', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    AppTab? selected;
    const bodyKey = Key('shell-body');
    await tester.pumpWidget(
      MaterialApp(
        home: AppScaffold(
          title: 'Status',
          subtitle: 'Node overview',
          currentTab: AppTab.status,
          onTabSelected: (tab) => selected = tab,
          body: const ColoredBox(key: bodyKey, color: AppColors.surface),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('GeoPulse'), findsOneWidget);
    expect(find.text('Status'), findsNWidgets(2));
    final nav = find.byType(BottomNav);
    for (final tab in AppTab.values) {
      final label = find.descendant(of: nav, matching: find.text(tab.label));
      expect(label, findsOneWidget);
      await tester.tap(label);
      await tester.pump();
      expect(selected, tab);
    }

    final bodyRect = tester.getRect(find.byKey(bodyKey));
    final navRect = tester.getRect(find.byType(BottomNav));
    expect(bodyRect.bottom, lessThanOrEqualTo(navRect.top));
  });

  testWidgets('sensor chart exposes value axis, limits, and current legend', (
    tester,
  ) async {
    final start = DateTime(2026, 12, 1, 11);
    final end = DateTime(2026, 12, 1, 12);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: SensorChart(
              points: const [22, 38],
              timestamps: [start, end],
              rangeStart: start,
              rangeEnd: end,
              minY: 0,
              maxY: 100,
              yUnit: '%',
              xLabels: const [
                '11 AM',
                '11:15 AM',
                '11:30 AM',
                '11:45 AM',
                '12 PM',
              ],
              semanticLabel: 'Soil moisture chart',
              currentLabel: 'Current reading',
              limits: const [
                ChartLimit(70, 'Warning 70%'),
                ChartLimit(90, 'Critical 90%'),
              ],
            ),
          ),
        ),
      ),
    );

    for (final label in [
      '100%',
      '75%',
      '50%',
      '25%',
      '0%',
      'Recorded data',
      'Current reading',
      'Warning 70%',
      'Critical 90%',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  });
}
