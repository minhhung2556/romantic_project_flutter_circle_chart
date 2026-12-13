## [2.1.0] - 13/12/2026

* **New**:
  * `CircleChartType.concentric`: one ring per item, nested like a radial bar chart, where a full turn is the total of all items, or `CircleChart.concentricMaxValue` when set, and every ring covers its value over that.
  * `CircleChartLayout`: `CircleChart.layout` places the info panel below the chart (`vertical`), on its right (`horizontal`) or follows the available width (`auto`, the default).
  * `CircleChart.showInfoPanel` hides or shows the info panel (total card and item cards).
  * `CircleChartItemCard`: a card per item with its icon, name, trend, description, share, value and progress bar. Use `itemBuilder` for your own card and `onItemSelected` to react to taps.
  * `CircleChartTotalCard`: a total card with the total value, the number of items and a stacked bar of every share. It shows the selected item when there is one and can be hidden with `showTotalCard`.
  * Total card customization: `totalCaption`, `totalValueFormatter`, `totalColor`, `showTotalPill`, `showTotalShareBar` and `totalCardBuilder` for your own card.
  * `CircleChart.dotDensity` sets how many dots the `dots` ring draws (from 0.5 to 2.5, default 1).
  * `CircleChartItemData.icon` and `CircleChartItemData.trend` for the item card.
  * `CircleChart.centerWidget` places any widget in the middle of the chart.
  * Animations follow [`flutter_motion_gate`](https://pub.dev/packages/flutter_motion_gate): when motion is not allowed the chart is drawn in its final state at once.
* **Changed**:
  * The color legend on the right and the total label under the chart are replaced by the total card and the item cards.
  * New package description and topics to make the package easier to find.
  * The example is now an interactive playground with every option.
* **Fixed**:
  * No ring type throws any more when the total value is zero.
  * The last item of the ring no longer covers the first one: the first item keeps its rounded start on top where the ring closes.
  * Selecting an item keeps its selection and its enlarged look when the parent rebuilds with equal items. `CircleChartItemData` now compares by value, and changed items clear the selection.
* **Notes**:
  * Existing code keeps working: `CircleChartType` keeps its existing values and their drawing. The default look changes because of the cards.
* **Tests**:
  * Widget tests for both layouts, every ring type, the total card, dot density, a closed motion gate and zero-value data.

## [2.0.0] - 09/12/2026

* **Breaking Changes**:
  * Requires Flutter 3.47.0 or newer and Dart 3.13.0 or newer.
  * Migrated from `package:flutter/material.dart` to the standalone [`material_ui`](https://pub.dev/packages/material_ui) package, following the [official migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui). Apps must depend on `material_ui` (it is pulled in transitively).
* **Improvements**:
  * Verified with Flutter 3.50.1 (Dart 3.14.0).
  * `flutter analyze` reports no issues.
  * Replaced deprecated APIs (`MaterialStateProperty`, `Color.withOpacity`, `Matrix4.translate`) and the removed `:` default value syntax.
* **Tests**:
  * Added widget tests for `CircleChart` covering all drawing types, selection, item changes and zero-value data.
* **Example**:
  * Migrated to `material_ui` and simplified the example app.
  * Added a floating button that randomizes the items, to show the animation when `items` changes.
  * Aligned the bundle id to `com.romanticdeveloper.example` on Android and iOS.
  * Upgraded the Android project (Gradle 9.5.0, Android Gradle Plugin 9.3.1, Kotlin 2.4.20) to build with Flutter 3.50.1.
  * Refreshed `demo.gif`.

## [1.0.0] - 27/06/2021

* First release version.
