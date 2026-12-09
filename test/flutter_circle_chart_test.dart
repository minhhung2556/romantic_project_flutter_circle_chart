import 'package:flutter_circle_chart/flutter_circle_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

List<CircleChartItemData> _items() => [
  CircleChartItemData(
    color: Colors.red,
    value: 100,
    name: 'Red',
    description: 'Red description',
  ),
  CircleChartItemData(
    color: Colors.green,
    value: 50.5,
    name: 'Green',
    description: 'Green description',
  ),
  CircleChartItemData(
    color: Colors.blue,
    value: 25,
    name: 'Blue',
    description: 'Blue description',
  ),
];

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  group('CircleChart', () {
    testWidgets('shows total value and every item label', (tester) async {
      await tester.pumpWidget(_wrap(CircleChart(items: _items())));
      await tester.pumpAndSettle();

      expect(find.text('175.50'), findsOneWidget);
      expect(find.text('100.00 Red'), findsOneWidget);
      expect(find.text('50.50 Green'), findsOneWidget);
      expect(find.text('25.00 Blue'), findsOneWidget);
    });

    for (final type in CircleChartType.values) {
      testWidgets('paints without errors for ${type.name}', (tester) async {
        await tester.pumpWidget(
          _wrap(CircleChart(items: _items(), chartType: type)),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final paint = find.descendant(
          of: find.byType(CircleChart),
          matching: find.byType(CustomPaint),
        );
        expect(paint, findsWidgets);
      });
    }

    testWidgets('chart size follows chartRadius', (tester) async {
      await tester.pumpWidget(
        _wrap(CircleChart(items: _items(), chartRadius: 80)),
      );
      await tester.pumpAndSettle();

      final customPaint = tester.widget<CustomPaint>(
        find
            .descendant(
              of: find.byType(CircleChart),
              matching: find.byType(CustomPaint),
            )
            .first,
      );
      expect(customPaint.size, const Size(160, 160));
    });

    testWidgets('tapping an item selects it and toggles it off', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(CircleChart(items: _items())));
      await tester.pumpAndSettle();

      expect(find.text('Green description'), findsNothing);

      await tester.tap(find.text('50.50 Green'));
      await tester.pumpAndSettle();
      expect(find.text('Green description'), findsOneWidget);
      // The label now shows the selected item value, once in the label and once in the item.
      expect(find.text('50.50'), findsOneWidget);
      expect(find.text('175.50'), findsNothing);

      await tester.tap(find.text('50.50 Green'));
      await tester.pumpAndSettle();
      expect(find.text('Green description'), findsNothing);
      expect(find.text('175.50'), findsOneWidget);
    });

    testWidgets('selecting another item replaces the selection', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(CircleChart(items: _items())));
      await tester.pumpAndSettle();

      await tester.tap(find.text('100.00 Red'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('25.00 Blue'));
      await tester.pumpAndSettle();

      expect(find.text('Red description'), findsNothing);
      expect(find.text('Blue description'), findsOneWidget);
    });

    testWidgets('changing items resets the selection and updates labels', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(CircleChart(items: _items())));
      await tester.pumpAndSettle();
      await tester.tap(find.text('100.00 Red'));
      await tester.pumpAndSettle();
      expect(find.text('Red description'), findsOneWidget);

      await tester.pumpWidget(
        _wrap(
          CircleChart(
            items: [
              CircleChartItemData(
                color: Colors.orange,
                value: 10,
                name: 'Orange',
                description: 'Orange description',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Red description'), findsNothing);
      expect(find.text('10.00 Orange'), findsOneWidget);
      expect(find.text('10.00'), findsOneWidget);
    });

    testWidgets('keeps the selection when animationOnItemsChanged is false', (
      tester,
    ) async {
      final items = _items();
      await tester.pumpWidget(
        _wrap(CircleChart(items: items, animationOnItemsChanged: false)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('100.00 Red'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _wrap(CircleChart(items: items, animationOnItemsChanged: false)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Red description'), findsOneWidget);
    });

    testWidgets('applies custom background color and border radius', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          CircleChart(
            items: _items(),
            backgroundColor: Colors.black,
            borderRadius: const Radius.circular(20),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(CircleChart),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, Colors.black);
      expect(decoration.borderRadius, BorderRadius.circular(20));
    });

    testWidgets('does not throw with an empty items list', (tester) async {
      for (final type in CircleChartType.values) {
        await tester.pumpWidget(
          _wrap(CircleChart(items: const [], chartType: type)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      expect(find.text('0.00'), findsOneWidget);
    });

    testWidgets('does not throw when every value is zero', (tester) async {
      final zero = [
        CircleChartItemData(
          color: Colors.red,
          value: 0,
          name: 'Zero',
          description: 'Nothing',
        ),
      ];
      for (final type in CircleChartType.values) {
        await tester.pumpWidget(
          _wrap(CircleChart(items: zero, chartType: type)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('disposes cleanly while the animation is running', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(CircleChart(items: _items())));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });
  });
}
