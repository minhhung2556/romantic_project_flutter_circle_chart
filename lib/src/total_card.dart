import 'package:material_ui/material_ui.dart';

import 'models.dart';

/// The summary card shown above the item cards: the total value, the number of
/// items and a stacked bar with the share of every item. When an item is
/// selected the card shows that item instead, and the other shares are dimmed.
class CircleChartTotalCard extends StatelessWidget {
  /// All the items of the chart.
  final List<CircleChartItemData> items;

  /// The selected item, or null to summarize every item.
  final CircleChartItemData? selected;

  /// Corner radius of the card.
  final Radius borderRadius;

  /// Padding inside the card.
  final EdgeInsets padding;

  /// Text style of the value. The caption and the details are derived from it.
  final TextStyle valueStyle;

  /// Caption shown above the value when no item is selected.
  final String caption;

  /// Formats the value shown on the card. Defaults to two decimals.
  final String Function(double value)? valueFormatter;

  /// Accent color of the card when no item is selected. A selected item uses its own color.
  final Color color;

  /// Whether to show the pill with the number of items, or the share of the selected item.
  final bool showPill;

  /// Whether to show the stacked bar with the share of every item.
  final bool showShareBar;

  /// Creates the card.
  const CircleChartTotalCard({
    super.key,
    required this.items,
    this.selected,
    this.borderRadius = const Radius.circular(8),
    this.padding = const EdgeInsets.all(12),
    this.caption = 'TOTAL',
    this.valueFormatter,
    this.color = Colors.white,
    this.showPill = true,
    this.showShareBar = true,
    this.valueStyle = const TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.bold,
    ),
  });

  @override
  Widget build(BuildContext context) {
    final total = calculateTotalValue(items);
    final item = selected;
    final value = item?.value ?? total;
    final share = total <= 0 ? 0.0 : value / total;
    final accent = item?.color ?? color;
    final base = valueStyle.color ?? Colors.white;
    final captionStyle = valueStyle.copyWith(
      color: base.withValues(alpha: 0.6),
      fontSize: (valueStyle.fontSize ?? 16) * 0.7,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.2,
    );
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(borderRadius),
        border: Border.all(color: accent.withValues(alpha: 0.5)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: item == null ? 0.18 : 0.32),
            accent.withValues(alpha: 0.05),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (item?.name ?? caption).toUpperCase(),
                      style: captionStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        valueFormatter?.call(value) ?? value.toStringAsFixed(2),
                        maxLines: 1,
                        style: valueStyle.copyWith(
                          fontSize: (valueStyle.fontSize ?? 16) * 1.75,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (showPill)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item == null
                        ? '${items.length} items'
                        : '${(share * 100).toStringAsFixed(0)}% of total',
                    style: captionStyle.copyWith(letterSpacing: 0.2),
                  ),
                ),
            ],
          ),
          if (showShareBar) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 6,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final e in items)
                      if (e.value > 0)
                        Expanded(
                          flex: (e.value * 1000).round().clamp(1, 1 << 30),
                          child: ColoredBox(
                            color: e.color.withValues(
                              alpha: item == null || item == e ? 1 : 0.25,
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
