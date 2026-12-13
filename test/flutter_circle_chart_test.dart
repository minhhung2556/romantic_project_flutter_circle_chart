import 'package:flutter_circle_chart/flutter_circle_chart.dart';
import 'package:flutter_motion_gate/flutter_motion_gate.dart';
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

final _chartFinder = find.byWidgetPredicate(
  (w) => w is CustomPaint && w.size == const Size(120, 120),
);

void main() {
  group('CircleChart', () {
    testWidgets('shows total value and a card per item', (tester) async {
      await tester.pumpWidget(_wrap(CircleChart(items: _items())));
      await tester.pumpAndSettle();

      expect(find.text('175.50'), findsOneWidget);
      expect(find.text('Red'), findsOneWidget);
      expect(find.text('Green'), findsOneWidget);
      expect(find.text('Blue'), findsOneWidget);
      expect(find.text('100.00'), findsOneWidget);
      expect(find.text('57%'), findsOneWidget);
      expect(find.text('Red description'), findsOneWidget);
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

    testWidgets('tapping a card selects it and toggles it off', (tester) async {
      final selected = <CircleChartItemData?>[];
      await tester.pumpWidget(
        _wrap(CircleChart(items: _items(), onItemSelected: selected.add)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Green'));
      await tester.pumpAndSettle();
      expect(selected.last?.name, 'Green');
      expect(find.text('175.50'), findsNothing);

      await tester.tap(find.text('Green'));
      await tester.pumpAndSettle();
      expect(selected.last, isNull);
      expect(find.text('175.50'), findsOneWidget);
    });

    testWidgets('selecting another item replaces the selection', (
      tester,
    ) async {
      final selected = <CircleChartItemData?>[];
      await tester.pumpWidget(
        _wrap(CircleChart(items: _items(), onItemSelected: selected.add)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Red'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Blue'));
      await tester.pumpAndSettle();

      expect(selected.last?.name, 'Blue');
    });

    testWidgets('itemBuilder replaces the default card and keeps taps', (
      tester,
    ) async {
      final selected = <CircleChartItemData?>[];
      await tester.pumpWidget(
        _wrap(
          CircleChart(
            items: _items(),
            onItemSelected: selected.add,
            itemBuilder: (context, item, share, isSelected) =>
                Text('custom ${item.name}'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CircleChartItemCard), findsNothing);
      await tester.tap(find.text('custom Red'));
      expect(selected.single?.name, 'Red');
    });

    testWidgets('showTotalCard false hides the total', (tester) async {
      await tester.pumpWidget(
        _wrap(CircleChart(items: _items(), showTotalCard: false)),
      );
      await tester.pumpAndSettle();
      expect(find.text('175.50'), findsNothing);
    });

    testWidgets('changing items resets the selection and updates labels', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(CircleChart(items: _items())));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Red'));
      await tester.pumpAndSettle();
      expect(find.text('175.50'), findsNothing);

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

      expect(find.text('Red'), findsNothing);
      expect(find.text('Orange'), findsOneWidget);
      expect(find.text('10.00'), findsNWidgets(2));
    });

    testWidgets('keeps the selection when animationOnItemsChanged is false', (
      tester,
    ) async {
      final items = _items();
      await tester.pumpWidget(
        _wrap(CircleChart(items: items, animationOnItemsChanged: false)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Red'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _wrap(CircleChart(items: items, animationOnItemsChanged: false)),
      );
      await tester.pumpAndSettle();

      expect(find.text('175.50'), findsNothing);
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

  group('layout, total card, dots and motion', () {
    for (final layout in CircleChartLayout.values) {
      for (final type in CircleChartType.values) {
        testWidgets('draws ${type.name} with ${layout.name} layout', (
          tester,
        ) async {
          await tester.pumpWidget(
            _wrap(
              CircleChart(
                items: _items(),
                chartType: type,
                layout: layout,
                chartRadius: 60,
                centerWidget: const Text('center'),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.text('center'), findsOneWidget);
          expect(find.byType(CircleChartTotalCard), findsOneWidget);
          expect(find.text('175.50'), findsOneWidget);
          await tester.tap(find.text('Red'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('horizontal layout puts the cards right of the chart', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          CircleChart(
            items: _items(),
            layout: CircleChartLayout.horizontal,
            chartRadius: 60,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final card = tester.getTopLeft(find.byType(CircleChartItemCard).first);
      final chart = tester.getTopRight(_chartFinder);
      expect(card.dx, greaterThanOrEqualTo(chart.dx));
    });

    testWidgets('vertical layout puts the cards below the chart', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          CircleChart(
            items: _items(),
            chartRadius: 60,
            layout: CircleChartLayout.vertical,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final card = tester.getTopLeft(find.byType(CircleChartItemCard).first);
      final chart = tester.getBottomLeft(_chartFinder);
      expect(card.dy, greaterThanOrEqualTo(chart.dy));
    });

    testWidgets('showInfoPanel false draws only the chart', (tester) async {
      await tester.pumpWidget(
        _wrap(CircleChart(items: _items(), showInfoPanel: false)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CircleChartItemCard), findsNothing);
      expect(find.byType(CircleChartTotalCard), findsNothing);
      expect(_chartFinder, findsOneWidget);
    });

    testWidgets('auto layout follows the viewport width', (tester) async {
      Future<void> pumpAt(double width) async {
        await tester.pumpWidget(
          _wrap(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: CircleChart(items: _items(), chartRadius: 60),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pumpAt(320);
      expect(
        tester.getTopLeft(find.byType(CircleChartItemCard).first).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(_chartFinder).dy),
      );
      await pumpAt(700);
      expect(
        tester.getTopLeft(find.byType(CircleChartItemCard).first).dx,
        greaterThanOrEqualTo(tester.getTopRight(_chartFinder).dx),
      );
      await pumpAt(320);
      expect(
        tester.getTopLeft(find.byType(CircleChartItemCard).first).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(_chartFinder).dy),
      );
    });

    testWidgets('the total card shows the selected item', (tester) async {
      await tester.pumpWidget(_wrap(CircleChart(items: _items())));
      await tester.pumpAndSettle();
      expect(find.text('TOTAL'), findsOneWidget);
      await tester.tap(find.text('Red'));
      await tester.pumpAndSettle();
      expect(find.text('TOTAL'), findsNothing);
      expect(find.text('RED'), findsOneWidget);
    });

    testWidgets('customizes the total card', (tester) async {
      await tester.pumpWidget(
        _wrap(
          CircleChart(
            items: _items(),
            totalCaption: 'Revenue',
            totalValueFormatter: (v) => '\$${v.round()}',
            showTotalPill: false,
            showTotalShareBar: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('REVENUE'), findsOneWidget);
      expect(find.text('TOTAL'), findsNothing);
      expect(find.textContaining('\$'), findsOneWidget);
      expect(find.textContaining('items'), findsNothing);
    });

    testWidgets('builds a custom total card', (tester) async {
      await tester.pumpWidget(
        _wrap(
          CircleChart(
            items: _items(),
            totalCardBuilder: (context, total, selected, items) =>
                Text('custom ${items.length} ${selected?.name}'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('custom ${_items().length} null'), findsOneWidget);
      expect(find.text('TOTAL'), findsNothing);
      await tester.tap(find.text('Red'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Red'), findsWidgets);
    });

    testWidgets('keeps the selection when rebuilt with equal items', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(CircleChart(items: _items())));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Red'));
      await tester.pumpAndSettle();
      // A new list with equal items, as a parent rebuild would produce.
      await tester.pumpWidget(_wrap(CircleChart(items: _items())));
      await tester.pumpAndSettle();
      expect(find.text('RED'), findsOneWidget);
      // Different values clear the selection.
      await tester.pumpWidget(
        _wrap(CircleChart(items: _items().take(2).toList())),
      );
      await tester.pumpAndSettle();
      expect(find.text('TOTAL'), findsOneWidget);
    });

    for (final density in [0.0, 0.5, 1.0, 2.5, 10.0]) {
      testWidgets('draws dots with density $density', (tester) async {
        await tester.pumpWidget(
          _wrap(
            CircleChart(
              items: _items(),
              chartType: CircleChartType.dots,
              dotDensity: density,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    for (final max in [null, 0.0, 1.0, 5000.0]) {
      testWidgets('draws concentric rings with max value $max', (tester) async {
        await tester.pumpWidget(
          _wrap(
            CircleChart(
              items: _items(),
              chartType: CircleChartType.concentric,
              concentricMaxValue: max,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('shows the final state at once when motion is disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(MotionGate(enabled: false, child: CircleChart(items: _items()))),
      );
      await tester.pump();

      expect(tester.hasRunningAnimations, isFalse);
      expect(find.text('175.50'), findsOneWidget);
    });

    testWidgets('does not throw when every value is zero', (tester) async {
      final zero = [
        for (final item in _items())
          CircleChartItemData(
            color: item.color,
            value: 0,
            name: item.name,
            description: item.description,
          ),
      ];
      for (final layout in CircleChartLayout.values) {
        for (final type in CircleChartType.values) {
          await tester.pumpWidget(
            _wrap(CircleChart(items: zero, chartType: type, layout: layout)),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    });
  });
}
