import 'dart:math';

import 'package:flutter_circle_chart/flutter_circle_chart.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _random = Random();
  late Map<CircleChartType, List<CircleChartItemData>> _items = _generate();

  Map<CircleChartType, List<CircleChartItemData>> _generate() => {
    for (final type in CircleChartType.values)
      type: List.generate(
        3,
        (index) => CircleChartItemData(
          color: _randomColor(),
          value: 100 + _random.nextDouble() * 1000,
          name: 'Item $index',
          description: 'Description of item $index.',
        ),
      ),
  };

  Color _randomColor() => Color.fromARGB(
    255,
    _random.nextInt(255),
    _random.nextInt(255),
    _random.nextInt(255),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Example',
      home: Scaffold(
        backgroundColor: const Color(0xff4C2882),
        appBar: AppBar(title: const Text('Flutter Circle Chart')),
        floatingActionButton: FloatingActionButton(
          tooltip: 'Randomize items',
          onPressed: () => setState(() => _items = _generate()),
          child: const Icon(Icons.refresh),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              for (final type in CircleChartType.values)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          type.name,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      CircleChart(chartType: type, items: _items[type]!),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
