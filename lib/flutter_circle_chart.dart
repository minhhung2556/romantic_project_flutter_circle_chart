import 'package:flutter_motion_gate/flutter_motion_gate.dart';
import 'package:material_ui/material_ui.dart';

import 'src/item_card.dart';
import 'src/models.dart';
import 'src/painter.dart';
import 'src/total_card.dart';

export 'src/item_card.dart' show CircleChartItemCard;
export 'src/models.dart'
    show
        CircleChartItemData,
        CircleChartLayout,
        CircleChartType,
        kCircleChartAutoPanelWidth,
        kCircleChartMaxDotDensity,
        kCircleChartMinDotDensity;
export 'src/total_card.dart' show CircleChartTotalCard;

/// An animated donut chart (despite its name, the widget draws a proportional
/// ring) used to display reports and infographics, with a total card and a list
/// of tappable item cards laid out [CircleChartLayout.vertical] or
/// [CircleChartLayout.horizontal] to the chart.
class CircleChart extends StatefulWidget {
  /// [backgroundColor] : the background of whole widget.
  final Color backgroundColor;

  /// [borderRadius] : the border radius of whole widget.
  final Radius borderRadius;

  /// [padding] : the padding of whole widget.
  final EdgeInsets padding;

  /// [duration] : use for the animation, triggered whenever the [items] changes or not by [animationOnItemsChanged].
  final Duration duration;

  /// [animationOnItemsChanged] : whether to replay the animation when [items] changes.
  final bool animationOnItemsChanged;

  /// [chartRadius] : radius to draw the circle.
  final double chartRadius;

  /// [chartType] : drawing type of the ring. See all [CircleChartType].
  final CircleChartType chartType;

  /// [chartStrokeWidth] : stroke width of the item value circle.
  final double chartStrokeWidth;

  /// [chartCircleBackgroundStrokeWidth] : stroke width of the dark circle behind the item value circle.
  final double chartCircleBackgroundStrokeWidth;

  /// See [labelTextStyle]
  final Radius labelBorderRadius;

  /// See [labelTextStyle]
  final EdgeInsets labelPadding;

  /// The total card shows the total value, or the value of the selected item. [labelTextStyle] is used for its value. [labelBorderRadius] & [labelPadding] are used for the card.
  final TextStyle labelTextStyle;

  /// [items] : is the data to draw.
  final List<CircleChartItemData> items;

  /// [itemPadding] : is the padding of each item card.
  final EdgeInsets itemPadding;

  /// [itemTextStyle] : is the text style of the title of each item card.
  final TextStyle itemTextStyle;

  /// [itemBuilder] : builds the card of each item instead of [CircleChartItemCard]. It receives the item, its share (0..1) of the total and whether it is selected. Taps are handled by the chart.
  final Widget Function(
    BuildContext context,
    CircleChartItemData item,
    double share,
    bool selected,
  )?
  itemBuilder;

  /// [onItemSelected] : called with the selected item, or null when the selection is cleared.
  final ValueChanged<CircleChartItemData?>? onItemSelected;

  /// [showTotalCard] : whether to show the [CircleChartTotalCard] above the item cards.
  final bool showTotalCard;

  /// [totalCardBuilder] : builds the total card instead of [CircleChartTotalCard]. It receives the total value, the selected item (or null) and all the items.
  final Widget Function(
    BuildContext context,
    double total,
    CircleChartItemData? selected,
    List<CircleChartItemData> items,
  )?
  totalCardBuilder;

  /// [totalCaption] : caption of the total card when no item is selected.
  final String totalCaption;

  /// [totalValueFormatter] : formats the value of the total card, for example to add a currency.
  final String Function(double value)? totalValueFormatter;

  /// [totalColor] : accent color of the total card when no item is selected.
  final Color totalColor;

  /// [showTotalPill] : whether the total card shows its pill (item count, or share of the selected item).
  final bool showTotalPill;

  /// [showTotalShareBar] : whether the total card shows the stacked bar with the share of every item.
  final bool showTotalShareBar;

  /// [showInfoPanel] : whether to show the info panel (the total card and the item cards). When false only the chart is drawn.
  final bool showInfoPanel;

  /// [layout] : where the info panel sits relative to the chart. By default ([CircleChartLayout.auto]) it follows the available width. See [CircleChartLayout].
  final CircleChartLayout layout;

  /// [dotDensity] : how many dots [CircleChartType.dots] draws. 1 is the default spacing; higher draws more, smaller dots. Clamped between [kCircleChartMinDotDensity] and [kCircleChartMaxDotDensity].
  final double dotDensity;

  /// [concentricMaxValue] : the value that fills a whole turn of a [CircleChartType.concentric] ring, so every ring is `value / concentricMaxValue` of a turn. Defaults to the total of all items.
  final double? concentricMaxValue;

  /// [centerWidget] : optional widget placed in the middle of the chart, for example a total or a logo. Keep it inside the hole of the ring.
  final Widget? centerWidget;

  /// [itemDescriptionTextStyle] : is the text style of description label of each item placed at the bottom of item label.
  final TextStyle itemDescriptionTextStyle;

  /// Create an CircleChart. It has a default style.
  const CircleChart({
    super.key,
    this.backgroundColor = const Color(0xff32074e),
    this.borderRadius = const Radius.circular(8),
    this.padding = const EdgeInsets.all(12),
    this.chartRadius = 60,
    this.labelPadding = const EdgeInsets.all(12),
    this.labelBorderRadius = const Radius.circular(8),
    this.labelTextStyle = const TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.bold,
    ),
    this.itemTextStyle = const TextStyle(color: Colors.white, fontSize: 12),
    this.itemDescriptionTextStyle = const TextStyle(
      color: Colors.white60,
      fontSize: 10,
    ),
    required this.items,
    this.chartType = CircleChartType.dots,
    this.chartStrokeWidth = 15,
    this.chartCircleBackgroundStrokeWidth = 20,
    this.itemPadding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    this.duration = const Duration(milliseconds: 600),
    this.animationOnItemsChanged = true,
    this.centerWidget,
    this.itemBuilder,
    this.onItemSelected,
    this.showTotalCard = true,
    this.totalCardBuilder,
    this.totalCaption = 'TOTAL',
    this.totalValueFormatter,
    this.totalColor = Colors.white,
    this.showTotalPill = true,
    this.showTotalShareBar = true,
    this.showInfoPanel = true,
    this.layout = CircleChartLayout.auto,
    this.dotDensity = 1.0,
    this.concentricMaxValue,
  });

  @override
  State<CircleChart> createState() => _CircleChartState();
}

class _CircleChartState extends State<CircleChart>
    with SingleTickerProviderStateMixin {
  CircleChartItemData? _selectedItem;
  late AnimationController _animationController;
  bool _motionActive = true;
  bool _started = false;

  @override
  void initState() {
    _animationController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _animationController.addListener(() {
      setState(() {});
    });
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motionActive = MotionGate.of(context);
    if (!_started) {
      _started = true;
      _startAnimation();
    } else if (!_motionActive && _animationController.isAnimating) {
      // The gate closed: show the final state instead of a half drawn chart.
      _animationController.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant CircleChart oldWidget) {
    // Items are compared by value, so rebuilding the parent with equal items
    // (for example from onItemSelected) keeps the selection and the animation.
    if (!_sameItems(oldWidget.items, widget.items)) {
      _selectedItem = null;
      if (widget.animationOnItemsChanged) {
        _startAnimation();
      }
    }
    super.didUpdateWidget(oldWidget);
  }

  bool _sameItems(List<CircleChartItemData> a, List<CircleChartItemData> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = calculateTotalValue(widget.items);
    return Container(
      padding: widget.padding,
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.all(widget.borderRadius),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (!widget.showInfoPanel) return Center(child: _buildChart());
          final horizontal = switch (widget.layout) {
            CircleChartLayout.horizontal => true,
            CircleChartLayout.vertical => false,
            CircleChartLayout.auto =>
              constraints.hasBoundedWidth &&
                  constraints.maxWidth >=
                      widget.chartRadius * 2 +
                          widget.padding.left +
                          kCircleChartAutoPanelWidth,
          };
          return horizontal
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildChart(),
                    SizedBox(width: widget.padding.left),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, c) => _buildCards(
                          total,
                          horizontal: true,
                          compact: c.maxWidth < 300,
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(child: _buildChart()),
                    _buildCards(total, horizontal: false),
                  ],
                );
        },
      ),
    );
  }

  Widget _buildChart() {
    return Stack(
      alignment: Alignment.center,
      children: [
        CustomPaint(
          painter: CircleChartPainter(
            items: widget.items,
            chartType: widget.chartType,
            chartRadius: widget.chartRadius,
            strokeWidth: widget.chartStrokeWidth,
            circleStrokeWidth: widget.chartCircleBackgroundStrokeWidth,
            animationValue: CurveTween(curve: Curves.easeInOutCirc)
                .evaluate(_animationController),
            selectedItem: _selectedItem,
            dotDensity: widget.dotDensity,
            concentricMaxValue: widget.concentricMaxValue,
          ),
          size: Size(widget.chartRadius * 2, widget.chartRadius * 2),
        ),
        if (widget.centerWidget != null) widget.centerWidget!,
      ],
    );
  }

  Widget _buildCards(
    double total, {
    required bool horizontal,
    bool compact = false,
  }) {
    final gap = widget.itemPadding.top;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showTotalCard)
          Padding(
            padding: EdgeInsets.only(top: horizontal ? 0 : gap),
            child:
                widget.totalCardBuilder?.call(
                  context,
                  total,
                  _selectedItem,
                  widget.items,
                ) ??
                CircleChartTotalCard(
                  items: widget.items,
                  selected: _selectedItem,
                  borderRadius: widget.labelBorderRadius,
                  padding: widget.labelPadding,
                  valueStyle: widget.labelTextStyle,
                  caption: widget.totalCaption,
                  valueFormatter: widget.totalValueFormatter,
                  color: widget.totalColor,
                  showPill: widget.showTotalPill,
                  showShareBar: widget.showTotalShareBar,
                ),
          ),
        ...widget.items.indexed.map(
          (e) => Padding(
            padding: EdgeInsets.only(
              top: e.$1 == 0 && horizontal && !widget.showTotalCard ? 0 : gap,
            ),
            child: _buildItem(e.$2, total, compact),
          ),
        ),
      ],
    );
  }

  Widget _buildItem(CircleChartItemData item, double total, bool compact) {
    final selected = _selectedItem == item;
    final share = total <= 0 ? 0.0 : item.value / total;
    void onTap() {
      setState(() => _selectedItem = selected ? null : item);
      widget.onItemSelected?.call(_selectedItem);
    }

    final builder = widget.itemBuilder;
    if (builder != null) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: builder(context, item, share, selected),
      );
    }
    return CircleChartItemCard(
      item: item,
      share: share,
      selected: selected,
      onTap: onTap,
      borderRadius: widget.borderRadius,
      padding: widget.itemPadding,
      titleStyle: widget.itemTextStyle,
      descriptionStyle: widget.itemDescriptionTextStyle,
      compact: compact,
    );
  }

  void _startAnimation() {
    if (_motionActive) {
      _animationController.forward(from: 0.1);
    } else {
      _animationController.value = 1;
    }
  }
}
