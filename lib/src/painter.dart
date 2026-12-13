import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'models.dart';

const _kTotalRad = 2 * math.pi;
const _kSelectedItemFactor = 1.3;

class CircleChartPainter extends CustomPainter {
  final double chartRadius;
  final List<CircleChartItemData> items;
  final CircleChartType chartType;
  final double strokeWidth;
  final double circleStrokeWidth;
  final double animationValue;
  final CircleChartItemData? selectedItem;
  final double dotDensity;
  final double? concentricMaxValue;

  const CircleChartPainter({
    required this.chartRadius,
    required this.items,
    required this.chartType,
    required this.strokeWidth,
    required this.circleStrokeWidth,
    this.animationValue = 1.0,
    this.selectedItem,
    this.dotDensity = 1.0,
    this.concentricMaxValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = chartRadius - circleStrokeWidth * 0.5;
    final totalValue = calculateTotalValue(items);
    // final count = items.length;
    final totalRad = animationValue * _kTotalRad;
    double startAngle = 0;

    if (chartType == CircleChartType.concentric) {
      _paintConcentric(
        canvas,
        center,
        (concentricMaxValue ?? 0) > 0 ? concentricMaxValue! : totalValue,
      );
      return;
    }

    /// draw circle background
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.black54
        ..strokeWidth = circleStrokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    if (totalValue <= 0) return;

    /// draw arc items
    switch (chartType) {
      case CircleChartType.bracelet:
        startAngle = (totalRad * items.first.value / totalValue);
        for (var i = 0; i < items.length; ++i) {
          var item = items[i];
          var sweepAngle = (totalRad * item.value / totalValue);
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: radius),
            startAngle,
            sweepAngle,
            false,
            Paint()
              ..strokeWidth =
                  strokeWidth *
                  (selectedItem == item ? _kSelectedItemFactor : 1)
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..style = PaintingStyle.stroke
              ..shader = ui.Gradient.radial(
                center,
                radius,
                [item.color.darker, item.color],
                [0.9, 1.0],
              ),
            //
          );
          startAngle += sweepAngle;
        }
        final first = items.first;
        _drawFirstStartCap(
          canvas,
          center,
          radius,
          totalRad * first.value / totalValue,
          Paint()
            ..shader = ui.Gradient.radial(
              center,
              radius,
              [first.color.darker, first.color],
              [0.9, 1.0],
            ),
          strokeWidth * (selectedItem == first ? _kSelectedItemFactor : 1),
        );
        break;
      case CircleChartType.gradient:
        final first = items.first;
        final firstSweep = totalRad * first.value / totalValue;
        final firstWidth =
            strokeWidth * (selectedItem == first ? _kSelectedItemFactor : 1);
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          0,
          firstSweep,
          false,
          Paint()
            ..strokeWidth = firstWidth
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke
            ..color = first.color,
        );
        startAngle = firstSweep;
        for (var i = 1; i < items.length; ++i) {
          var item = items[i];
          var sweepAngle = totalRad * item.value / totalValue;
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: radius),
            startAngle,
            sweepAngle,
            false,
            Paint()
              ..strokeWidth =
                  strokeWidth *
                  (selectedItem == item ? _kSelectedItemFactor : 1)
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..style = PaintingStyle.stroke
              ..shader = ui.Gradient.sweep(
                center,
                [item.color, item.color.darker],
                [0.0, 1.0],
                TileMode.clamp,
                startAngle,
                startAngle + sweepAngle,
              ),
          );
          startAngle += sweepAngle;
        }
        _drawFirstStartCap(
          canvas,
          center,
          radius,
          0,
          Paint()..color = first.color,
          firstWidth,
        );
        break;
      case CircleChartType.dots:
        final density = dotDensity.clamp(
          kCircleChartMinDotDensity,
          kCircleChartMaxDotDensity,
        );
        // Distance between two dot centers. A density of 1 keeps the original spacing.
        final spacing = strokeWidth * 1.5 / density;
        // Dots shrink when they would touch each other at a high density.
        final dotDiameter = math.min(strokeWidth, spacing * 0.8);
        var totalDots = ((totalRad * radius) / spacing).round();
        totalDots = totalDots + 3 - totalDots % 3;
        // print('CircleChartPainter.paint: totalDots=$totalDots');
        var startPoint = Offset(center.dx + radius, center.dy);
        Offset c = startPoint;
        // var totalDots = 18;
        var totalCount = 0;
        for (var item in items) {
          var percent = item.value / totalValue;
          late int count;
          if (item == items.last) {
            count = totalDots - totalCount;
          } else {
            count = (percent * totalDots).round();
          }

          // print(
          //     'CircleChartPainter.paint: ${item.value.toStringAsFixed(2)} ~ $percent ~ $count dots');
          final da = totalRad / totalDots;
          for (var i = 0; i < count; ++i) {
            canvas.drawCircle(
              c,
              dotDiameter *
                  0.5 *
                  (selectedItem == item ? _kSelectedItemFactor : 1),
              Paint()
                ..color = item.color
                ..style = PaintingStyle.fill,
              //
            );
            c = c.rotate(center, da);
          }
          totalCount += count;
        }
        break;
      case CircleChartType.concentric:
        break; // drawn above
      case CircleChartType.solid:
        for (var item in items) {
          var sweepAngle = (totalRad * item.value / totalValue);
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: radius),
            startAngle,
            sweepAngle,
            false,
            Paint()
              ..color = item.color
              ..strokeWidth =
                  strokeWidth *
                  (selectedItem == item ? _kSelectedItemFactor : 1)
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..style = PaintingStyle.stroke,
          );
          startAngle += sweepAngle;
        }
        final first = items.first;
        _drawFirstStartCap(
          canvas,
          center,
          radius,
          0,
          Paint()..color = first.color,
          strokeWidth * (selectedItem == first ? _kSelectedItemFactor : 1),
        );
        break;
    }
  }

  /// One ring per item, outermost first. Every ring starts on the left and runs
  /// counter-clockwise; a full turn is 100%, so every ring covers the same share
  /// of the total as the percentage shown on its item card.
  void _paintConcentric(Canvas canvas, Offset center, double fullTurnValue) {
    final count = items.length;
    if (count == 0) return;
    // Rings share the room between the outer edge and a hole of a quarter of the radius.
    final room = chartRadius * 0.75;
    final thickness = math.min(strokeWidth, room / (count * 1.3));
    final step = count == 1 ? 0.0 : (room - thickness) / (count - 1);
    final gap = math.min(step, thickness * 1.3);
    final pitch = count == 1 ? 0.0 : math.min(step, thickness + gap);
    for (var i = 0; i < count; ++i) {
      final item = items[i];
      final radius = chartRadius - thickness * 0.5 - pitch * i;
      if (radius <= 0) break;
      final rect = Rect.fromCircle(center: center, radius: radius);
      final selected = selectedItem == item;
      final width = thickness * (selected ? _kSelectedItemFactor : 1);
      // thin guide and soft track behind the ring
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = item.color.withValues(alpha: 0.35)
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke,
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = Colors.black26
          ..strokeWidth = thickness
          ..style = PaintingStyle.stroke,
      );
      if (fullTurnValue <= 0 || item.value <= 0) continue;
      final sweep =
          animationValue *
          _kTotalRad *
          math.min(item.value / fullTurnValue, 1.0);
      // Round caps extend the stroke by half its width at both ends, so the
      // arc is inset by that amount to keep the visible length proportional.
      final cap = width / 2 / radius;
      final inner = sweep - 2 * cap;
      final paint = Paint()
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke
        ..color = item.color;
      if (inner <= 0) {
        final angle = math.pi - sweep / 2;
        canvas.drawCircle(
          Offset(
            center.dx + radius * math.cos(angle),
            center.dy + radius * math.sin(angle),
          ),
          width / 2 * math.min(1.0, sweep / (2 * cap)),
          paint..style = PaintingStyle.fill,
        );
      } else {
        canvas.drawArc(rect, math.pi - cap, -inner, false, paint);
      }
    }
  }

  /// Redraws the rounded start cap of the first item on top of the others, so the
  /// last item only overlaps the one before it and the first item stays above
  /// the last one where the ring closes.
  void _drawFirstStartCap(
    Canvas canvas,
    Offset center,
    double radius,
    double angle,
    Paint paint,
    double width,
  ) {
    final point = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    canvas.drawCircle(point, width / 2, paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

extension _ColorEx on Color {
  /// build a color darker from its origin.
  Color get darker => Color.alphaBlend(withValues(alpha: 0.5), Colors.black);
}

extension _OffsetEx on Offset {
  /// rotate a point by a [alphaRad] around a circle that has the [center] point.
  Offset rotate(Offset center, double alphaRad) {
    if (alphaRad == double.infinity || alphaRad == double.negativeInfinity) {
      return this;
    }
    // print('rotate: $center, $alphaRad');
    var matrix = Matrix4.translationValues(-center.dx, -center.dy, 0);
    var p = MatrixUtils.transformPoint(matrix, this);
    matrix = Matrix4.identity()..rotateZ(alphaRad);
    p = MatrixUtils.transformPoint(matrix, p);
    matrix = Matrix4.translationValues(center.dx, center.dy, 0);
    p = MatrixUtils.transformPoint(matrix, p);
    return p;
  }
}
