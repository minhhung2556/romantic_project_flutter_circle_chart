import 'package:material_ui/material_ui.dart';

/// The data is used to draw the [CircleChart]
/// Each item has [CircleChartItemData.value] and the [CircleChart] will calculate the total value itself and display it in the total card.
class CircleChartItemData {
  /// [color] : color to draw.
  final Color color;

  /// [value] : value to calculate its part of the [CircleChart].
  final double value;

  /// [name] : is used to call each item.
  final String name;

  /// [description] : Item description is used to describe more details each item.
  final String description;

  /// [icon] : optional icon shown on the item card.
  final IconData? icon;

  /// [trend] : optional change shown on the item card, for example `+12%`. A leading `-` is drawn in red, anything else in green.
  final String? trend;

  /// Constructor
  CircleChartItemData({
    required this.color,
    required this.value,
    required this.name,
    required this.description,
    this.icon,
    this.trend,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CircleChartItemData &&
          other.color == color &&
          other.value == value &&
          other.name == name &&
          other.description == description &&
          other.icon == icon &&
          other.trend == trend;

  @override
  int get hashCode => Object.hash(color, value, name, description, icon, trend);
}

/// Drawing types of [CircleChart]
/// [CircleChartType.solid] draws items in solid colors.
/// [CircleChartType.gradient] draws items in gradients from their [CircleChartItemData.color] darker to their origin color.
/// [CircleChartType.bracelet] like as gradient, but it come from the center, make the chart like a bracelet.
/// [CircleChartType.dots] draws items in dots with their [CircleChartItemData.color].
/// [CircleChartType.concentric] draws one ring per item, nested like a radial bar chart. A full turn is the total of all items by default, or `concentricMaxValue` when set, so every ring covers `value / full turn`.
enum CircleChartType { solid, gradient, bracelet, dots, concentric }

/// Minimum accepted by [CircleChart.dotDensity].
const double kCircleChartMinDotDensity = 0.5;

/// Maximum accepted by [CircleChart.dotDensity].
const double kCircleChartMaxDotDensity = 2.5;

/// Smallest width the info panel needs, next to the chart, for [CircleChartLayout.auto] to choose [CircleChartLayout.horizontal].
const double kCircleChartAutoPanelWidth = 240;

/// Where the info panel (the total card and the item cards) sits relative to the chart.
/// [CircleChartLayout.vertical] puts it below the chart.
/// [CircleChartLayout.horizontal] puts it on the right of the chart.
/// [CircleChartLayout.auto] switches between the two as the available width changes: horizontal when the panel gets at least [kCircleChartAutoPanelWidth] next to the chart, vertical otherwise.
enum CircleChartLayout { vertical, horizontal, auto }

/// calculate total value
double calculateTotalValue(List<CircleChartItemData> items) {
  double a = 0;
  for (var item in items) {
    a += item.value;
  }
  return a;
}
