import 'package:material_ui/material_ui.dart';

import 'models.dart';

/// The default card of an item of the chart: icon, name, trend, description,
/// share, value and a progress bar, all in one tappable card.
class CircleChartItemCard extends StatelessWidget {
  /// The item to describe.
  final CircleChartItemData item;

  /// Share of the item in the total, from 0 to 1.
  final double share;

  /// Whether the item is selected.
  final bool selected;

  /// Called when the card is tapped.
  final VoidCallback? onTap;

  /// Corner radius of the card.
  final Radius borderRadius;

  /// Padding inside the card.
  final EdgeInsets padding;

  /// Text style of the name.
  final TextStyle titleStyle;

  /// Text style of the description.
  final TextStyle descriptionStyle;

  /// Whether to draw a narrow version: a smaller avatar and a one line description.
  /// [CircleChart] uses it when the cards share a row with the chart and have little width.
  final bool compact;

  /// Creates the card.
  const CircleChartItemCard({
    super.key,
    required this.item,
    required this.share,
    this.selected = false,
    this.onTap,
    this.borderRadius = const Radius.circular(8),
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    this.titleStyle = const TextStyle(color: Colors.white, fontSize: 12),
    this.descriptionStyle = const TextStyle(
      color: Colors.white60,
      fontSize: 10,
    ),
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.all(borderRadius);
    final trend = item.trend;
    final up = trend == null || !trend.trim().startsWith('-');
    final trendColor = up ? Colors.greenAccent : Colors.redAccent;
    return Material(
      color: selected
          ? item.color.withValues(alpha: 0.25)
          : Colors.white.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: selected ? item.color : Colors.transparent),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: padding.copyWith(
            top: padding.top + 4,
            bottom: padding.bottom + 4,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: compact ? 14 : 20,
                backgroundColor: item.color,
                child: item.icon == null
                    ? null
                    : Icon(
                        item.icon,
                        color: Colors.white,
                        size: compact ? 16 : 24,
                      ),
              ),
              SizedBox(width: compact ? padding.left * 0.5 : padding.left),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: titleStyle.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (trend != null) ...[
                          Icon(
                            up ? Icons.arrow_upward : Icons.arrow_downward,
                            size: 14,
                            color: trendColor,
                          ),
                          Text(
                            trend,
                            style: descriptionStyle.copyWith(color: trendColor),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.description,
                      style: descriptionStyle,
                      maxLines: compact ? 1 : null,
                      overflow: compact ? TextOverflow.ellipsis : null,
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: share.clamp(0.0, 1.0),
                        minHeight: 6,
                        color: item.color,
                        backgroundColor: Colors.white12,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: compact ? padding.left * 0.5 : padding.left),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${(share * 100).toStringAsFixed(0)}%',
                    style: titleStyle.copyWith(
                      fontSize:
                          (titleStyle.fontSize ?? 12) * (compact ? 1.25 : 1.5),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(item.value.toStringAsFixed(2), style: descriptionStyle),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
