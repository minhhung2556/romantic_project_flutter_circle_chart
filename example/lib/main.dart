import 'dart:math';

import 'package:flutter_circle_chart/flutter_circle_chart.dart';
import 'package:flutter_motion_gate/flutter_motion_gate.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MyApp());

/// The main options of the package: pick a ring type and a layout, tune the
/// chart and toggle the panels. Each item carries several pieces of information (icon, name,
/// value, share, trend and description) that are shown in its card.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _Info {
  final String title;
  final String trend;
  final Color color;
  final IconData icon;
  final String description;

  const _Info(this.title, this.trend, this.color, this.icon, this.description);
}

class _MyAppState extends State<MyApp> {
  final _random = Random();
  static const _infos = [
    _Info(
      'Profile',
      '+12%',
      Color(0xffff8a3d),
      Icons.person,
      'Accounts completed their profile.',
    ),
    _Info(
      'Favorites',
      '+4%',
      Color(0xff8e44ad),
      Icons.favorite,
      'Items saved to the favorites list.',
    ),
    _Info(
      'Storage',
      '-2%',
      Color(0xffe74c3c),
      Icons.cloud,
      'Files synced to the cloud storage.',
    ),
    _Info(
      'Home',
      '+9%',
      Color(0xff1abc9c),
      Icons.home,
      'Sessions that started on the home page.',
    ),
    _Info(
      'Rating',
      '+1%',
      Color(0xff7cb342),
      Icons.star,
      'Reviews rated four stars or more.',
    ),
  ];
  static const _backgrounds = [
    Color(0xff32074e),
    Color(0xff102a43),
    Color(0xff1b1b1b),
    Color(0xff0b3d2e),
  ];

  CircleChartType _type = CircleChartType.dots;
  CircleChartLayout _layout = CircleChartLayout.auto;
  double _dotDensity = 1;
  double _radius = 80;
  double _stroke = 15;
  int _backgroundIndex = 0;
  bool _showTotal = true;
  bool _showInfo = true;
  bool _showIcons = true;
  bool _motion = true;
  late List<double> _values = _randomValues();

  List<double> _randomValues() =>
      List.generate(_infos.length, (_) => 100 + _random.nextDouble() * 1000);

  // The biggest ring fills four fifths of a turn, so every ring stays readable.
  double get _concentricMax => _values.reduce(max) * 1.25;

  List<CircleChartItemData> get _items => [
    for (var i = 0; i < _infos.length; i++)
      CircleChartItemData(
        color: _infos[i].color,
        value: _values[i],
        name: _infos[i].title,
        description: _infos[i].description,
        trend: _infos[i].trend,
        icon: _showIcons ? _infos[i].icon : null,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Example',
      theme: ThemeData.dark(),
      home: Scaffold(
        appBar: AppBar(title: const Text('Flutter Circle Chart')),
        floatingActionButton: FloatingActionButton(
          tooltip: 'Randomize items',
          onPressed: () => setState(() => _values = _randomValues()),
          child: const Icon(Icons.refresh),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
          children: [
            MotionGate(
              enabled: _motion,
              child: CircleChart(
                key: ValueKey('$_type$_layout$_radius$_stroke'),
                chartType: _type,
                chartRadius: _radius,
                chartStrokeWidth: _stroke,
                backgroundColor: _backgrounds[_backgroundIndex],
                layout: _layout,
                dotDensity: _dotDensity,
                concentricMaxValue: _concentricMax,
                showTotalCard: _showTotal,
                showInfoPanel: _showInfo,
                items: _items,
              ),
            ),
            _section('Ring type'),
            _chips(
              CircleChartType.values,
              _type,
              (v) => setState(() => _type = v),
            ),
            _section('Layout'),
            _chips(
              CircleChartLayout.values,
              _layout,
              (v) => setState(() => _layout = v),
            ),
            _section('Size'),
            _slider(
              'Radius',
              _radius,
              50,
              110,
              (v) => setState(() => _radius = v),
            ),
            _slider(
              'Stroke width',
              _stroke,
              6,
              30,
              (v) => setState(() => _stroke = v),
            ),
            if (_type == CircleChartType.dots)
              _slider(
                'Dot density',
                _dotDensity,
                kCircleChartMinDotDensity,
                kCircleChartMaxDotDensity,
                (v) => setState(() => _dotDensity = v),
              ),
            _section('Options'),
            _switch(
              'Info panel',
              _showInfo,
              (v) => setState(() => _showInfo = v),
            ),
            _switch(
              'Total card',
              _showTotal,
              (v) => setState(() => _showTotal = v),
            ),
            _switch(
              'Icons on cards',
              _showIcons,
              (v) => setState(() => _showIcons = v),
            ),
            _switch(
              'Animations allowed (motion gate)',
              _motion,
              (v) => setState(() => _motion = v),
            ),
            _section('Background'),
            Row(
              children: [
                for (var i = 0; i < _backgrounds.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: GestureDetector(
                      onTap: () => setState(() => _backgroundIndex = i),
                      child: CircleAvatar(
                        backgroundColor: _backgrounds[i],
                        radius: 16,
                        child: _backgroundIndex == i
                            ? const Icon(Icons.check, size: 16)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String text) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 6),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
  );

  Widget _chips<T extends Enum>(
    List<T> values,
    T selected,
    ValueChanged<T> onChanged,
  ) => Wrap(
    spacing: 8,
    children: [
      for (final v in values)
        ChoiceChip(
          label: Text(v.name),
          selected: v == selected,
          onSelected: (_) => onChanged(v),
        ),
    ],
  );

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) => Row(
    children: [
      SizedBox(width: 110, child: Text(label)),
      Expanded(
        child: Slider(value: value, min: min, max: max, onChanged: onChanged),
      ),
      SizedBox(width: 40, child: Text(value.toStringAsFixed(1))),
    ],
  );

  Widget _switch(String label, bool value, ValueChanged<bool> onChanged) =>
      SwitchListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        title: Text(label),
        value: value,
        onChanged: onChanged,
      );
}
