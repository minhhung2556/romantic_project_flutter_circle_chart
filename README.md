# Romantic Project - Flutter Circle Chart

A circle chart with four drawing types. Each item is a tappable legend entry that highlights its part of the chart.

![Demo](./demo.gif)

## Features

- **Four drawing types:** `solid`, `gradient`, `bracelet` and `dots`, selected through `CircleChartType`.
- **Total and selection label:** shows the total value, or the value of the selected item.
- **Tappable legend:** tapping an item enlarges its part of the chart and shows its description; tapping it again clears the selection.
- **Animated:** the chart animates on first display and, optionally, whenever `items` changes.
- **Customizable:** colors, radius, stroke widths, paddings and text styles.

## Usage samples

The [example](https://pub.dev/packages/flutter_circle_chart/example) shows all four drawing types. The samples below cover options that the example does not show.

**Change the style**

```dart
CircleChart(
  chartType: CircleChartType.solid,
  chartRadius: 80,
  chartStrokeWidth: 20,
  chartCircleBackgroundStrokeWidth: 26,
  backgroundColor: Colors.black87,
  duration: const Duration(seconds: 1),
  items: [
    CircleChartItemData(
      color: Colors.orange,
      value: 320,
      name: 'Food',
      description: 'Groceries and restaurants',
    ),
    CircleChartItemData(
      color: Colors.teal,
      value: 180,
      name: 'Transport',
      description: 'Fuel and public transport',
    ),
  ],
)
```

**Keep the selection when the items change**

The selected item is matched by instance. Pass the same `CircleChartItemData` objects and set `animationOnItemsChanged` to `false` to keep the selection and skip the animation when the widget rebuilds.

```dart
CircleChart(items: items, animationOnItemsChanged: false)
```

## Customization

`CircleChart`

| Parameter | Type | Default | Description |
|---|---|---|---|
| `items` | `List<CircleChartItemData>` | required | The data to draw. An empty list, or a list whose values sum to 0, draws only the background circle. |
| `chartType` | `CircleChartType` | `dots` | Drawing type. |
| `chartRadius` | `double` | `60` | Radius of the chart. |
| `chartStrokeWidth` | `double` | `15` | Stroke width of the item arcs. |
| `chartCircleBackgroundStrokeWidth` | `double` | `20` | Stroke width of the dark circle behind the items. |
| `backgroundColor` | `Color` | `Color(0xff32074e)` | Background of the whole widget. |
| `borderRadius` | `Radius` | `Radius.circular(8)` | Corner radius of the whole widget and of each legend item. |
| `padding` | `EdgeInsets` | `EdgeInsets.all(12)` | Padding of the whole widget. |
| `duration` | `Duration` | `600 ms` | Duration of the animation. |
| `animationOnItemsChanged` | `bool` | `true` | Replays the animation and clears the selection when `items` changes. |
| `labelTextStyle` | `TextStyle` | white, 16, bold | Text style of the total value label. |
| `labelBorderRadius` | `Radius` | `Radius.circular(8)` | Corner radius of the label background. |
| `labelPadding` | `EdgeInsets` | `EdgeInsets.all(12)` | Padding of the label. |
| `itemPadding` | `EdgeInsets` | `symmetric(horizontal: 12, vertical: 8)` | Padding of each legend item. |
| `itemTextStyle` | `TextStyle` | white, 12 | Text style of each legend item. |
| `itemDescriptionTextStyle` | `TextStyle` | white60, 10 | Text style of the description shown for the selected item. |

`CircleChartItemData`

| Parameter | Type | Default | Description |
|---|---|---|---|
| `color` | `Color` | required | Color of the item. |
| `value` | `double` | required | Value that defines the size of the item part. |
| `name` | `String` | required | Name shown in the legend. |
| `description` | `String` | required | Details shown when the item is selected. |

`CircleChartType`

| Value | Description |
|---|---|
| `solid` | Items in solid colors. |
| `gradient` | Items in gradients from a darker shade to the item color. |
| `bracelet` | Like `gradient`, but the gradient starts from the center, like a bracelet. |
| `dots` | Items drawn as dots. |

## Development environment

```
Flutter 3.50.1 (channel stable), Dart 3.14.0
```

Requires Flutter >= 3.47.0. This package uses [`material_ui`](https://pub.dev/packages/material_ui) instead of `package:flutter/material.dart`. If your app still imports `package:flutter/material.dart`, see the [migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui).
