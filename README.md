# Romantic Project - Flutter Circle Chart

Animated donut charts for Flutter with solid, gradient, bracelet and dotted rings, a total card and a list of tappable item cards. (The package is named `circle chart` for historical reasons.)

![Demo](./demo.gif)

## Features

- **Five ring types:** `solid`, `gradient`, `bracelet`, `dots` and `concentric`, selected through `CircleChartType`.
- **Adjustable dots:** `dotDensity` sets how many dots the `dots` ring draws.
- **Responsive layout:** the info panel sits below the chart (`vertical`) or on its right (`horizontal`); `auto` (default) switches between them as the width changes. Selected through `CircleChartLayout`.
- **Info panel:** the total card and the item cards can be hidden with `showInfoPanel`.
- **Center widget:** any widget in the middle of the ring.
- **Motion aware:** follows [`flutter_motion_gate`](https://pub.dev/packages/flutter_motion_gate), so the chart is drawn at once when animations are disabled.
- **Total card:** shows the total value, the number of items and the share of every item, or the selected item.
- **Item cards:** every item gets a card with its icon, name, trend, description, share, value and progress bar; tapping a card highlights its part of the chart and tapping it again clears the selection.
- **Animated:** the chart animates on first display and, optionally, whenever `items` changes.
- **Customizable:** colors, radius, stroke widths, paddings and text styles.

## Usage samples

The [example](https://pub.dev/packages/flutter_circle_chart/example) is an interactive playground with every ring type, layout and option. The samples below cover options that the example does not show.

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
| `items` | `List<CircleChartItemData>` | required | The data to draw. |
| `chartType` | `CircleChartType` | `dots` | Drawing type of the ring. |
| `concentricMaxValue` | `double?` | `null` | The value that fills a whole turn of a `concentric` ring. When null, the total of all items is used. |
| `dotDensity` | `double` | `1.0` | How many dots the `dots` ring draws, from `kCircleChartMinDotDensity` (0.5) to `kCircleChartMaxDotDensity` (2.5). Higher values draw more, smaller dots. |
| `layout` | `CircleChartLayout` | `auto` | Info panel below the chart (`vertical`), on its right (`horizontal`), or chosen from the available width (`auto`). |
| `showInfoPanel` | `bool` | `true` | Shows the info panel (total card and item cards); when `false` only the chart is drawn. |
| `centerWidget` | `Widget?` | `null` | Widget placed in the middle of the chart. |
| `itemBuilder` | `Widget Function(BuildContext, CircleChartItemData, double, bool)?` | `null` | Builds the card of each item (item, share from 0 to 1, selected) instead of `CircleChartItemCard`. |
| `onItemSelected` | `ValueChanged<CircleChartItemData?>?` | `null` | Called with the selected item, or `null` when cleared. |
| `showTotalCard` | `bool` | `true` | Shows the total card above the item cards. |
| `totalCaption` | `String` | `'TOTAL'` | Caption of the total card when no item is selected. |
| `totalValueFormatter` | `String Function(double)?` | `null` | Formats the value of the total card (two decimals by default). |
| `totalColor` | `Color` | `Colors.white` | Accent color of the total card when no item is selected. |
| `showTotalPill` | `bool` | `true` | Shows the pill with the item count, or the share of the selected item. |
| `showTotalShareBar` | `bool` | `true` | Shows the stacked bar with the share of every item. |
| `totalCardBuilder` | `Widget Function(BuildContext, double, CircleChartItemData?, List<CircleChartItemData>)?` | `null` | Builds your own total card instead of `CircleChartTotalCard`. |
| `chartRadius` | `double` | `60` | Radius of the chart. |
| `chartStrokeWidth` | `double` | `15` | Stroke width of the item arcs. |
| `chartCircleBackgroundStrokeWidth` | `double` | `20` | Stroke width of the dark circle behind the items. |
| `backgroundColor` | `Color` | `Color(0xff32074e)` | Background of the whole widget. |
| `borderRadius` | `Radius` | `Radius.circular(8)` | Corner radius of the whole widget and of each item card. |
| `padding` | `EdgeInsets` | `EdgeInsets.all(12)` | Padding of the whole widget. |
| `duration` | `Duration` | `600 ms` | Duration of the animation. |
| `animationOnItemsChanged` | `bool` | `true` | Replays the animation and clears the selection when `items` changes. |
| `labelTextStyle` | `TextStyle` | white, 16, bold | Text style of the value in the total card. |
| `labelBorderRadius` | `Radius` | `Radius.circular(8)` | Corner radius of the total card. |
| `labelPadding` | `EdgeInsets` | `EdgeInsets.all(12)` | Padding of the total card. |
| `itemPadding` | `EdgeInsets` | `symmetric(horizontal: 12, vertical: 8)` | Padding of each item card. |
| `itemTextStyle` | `TextStyle` | white, 12 | Text style of the item card title. |
| `itemDescriptionTextStyle` | `TextStyle` | white60, 10 | Text style of the item card description. |

`CircleChartItemData`

| Parameter | Type | Default | Description |
|---|---|---|---|
| `color` | `Color` | required | Color of the item. |
| `value` | `double` | required | Value that defines the size of the item part. |
| `name` | `String` | required | Name shown on the card. |
| `description` | `String` | required | Details shown on the card. |
| `icon` | `IconData?` | `null` | Icon shown on the card of the item. |
| `trend` | `String?` | `null` | Change shown on the card, for example `+12%`; a leading `-` is red. |

`CircleChartLayout`

| Value | Description |
|---|---|
| `vertical` | The info panel below the chart. |
| `horizontal` | The info panel on the right of the chart. |
| `auto` | `horizontal` when the panel gets at least `kCircleChartAutoPanelWidth` (240) next to the chart, `vertical` otherwise; follows the width as it changes. |

`CircleChartType`

| Value | Description |
|---|---|
| `solid` | Items in solid colors. |
| `gradient` | Items in gradients from a darker shade to the item color. |
| `bracelet` | Like `gradient`, but the gradient starts from the center, like a bracelet. |
| `concentric` | One ring per item, nested like a radial bar chart. A full turn is the total of all items, or `concentricMaxValue` when set; every ring covers `value / full turn`. |
| `dots` | Items drawn as dots. |

## Development environment

```
Flutter 3.50.1 (channel stable), Dart 3.14.0
```

Requires Flutter >= 3.47.0. This package uses [`material_ui`](https://pub.dev/packages/material_ui) instead of `package:flutter/material.dart`. If your app still imports `package:flutter/material.dart`, see the [migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui).
