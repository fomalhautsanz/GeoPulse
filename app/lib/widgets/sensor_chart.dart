import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class ChartBand {
  const ChartBand(this.from, this.to, this.color);
  final double from;
  final double to;
  final Color color;
}

class ChartLimit {
  const ChartLimit(this.value, this.label);
  final double value;
  final String label;
}

class SensorChart extends StatelessWidget {
  const SensorChart({
    super.key,
    required this.points,
    required this.timestamps,
    required this.rangeStart,
    required this.rangeEnd,
    required this.minY,
    required this.maxY,
    required this.yUnit,
    required this.xLabels,
    required this.semanticLabel,
    required this.currentLabel,
    this.bands = const [],
    this.limits = const [],
    this.height = 160,
  });

  final List<double> points;
  final List<DateTime> timestamps;
  final DateTime rangeStart;
  final DateTime rangeEnd;
  final double minY;
  final double maxY;
  final String yUnit;
  final List<String> xLabels;
  final String semanticLabel;
  final String currentLabel;
  final List<ChartBand> bands;
  final List<ChartLimit> limits;
  final double height;

  @override
  Widget build(BuildContext context) {
    final tickValues = [
      for (var i = 0; i <= 4; i++) maxY - (maxY - minY) * i / 4,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            const _ChartLegend(
              color: AppColors.chartLine,
              label: 'Recorded data',
              line: true,
            ),
            _ChartLegend(
              color: AppColors.chartEndDot,
              label: currentLabel,
              line: false,
            ),
            for (final limit in limits)
              _ChartLegend(
                color: AppColors.chartLimitLine,
                label: limit.label,
                line: true,
                dashed: true,
              ),
          ],
        ),
        const SizedBox(height: 8),
        Semantics(
          label: semanticLabel,
          child: SizedBox(
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 44,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final value in tickValues)
                        Text(
                          '${_formatAxisValue(value)}$yUnit',
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 10,
                            height: 1,
                            color: AppColors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: CustomPaint(
                    painter: _ChartPainter(
                      points: points,
                      timestamps: timestamps,
                      rangeStart: rangeStart,
                      rangeEnd: rangeEnd,
                      minY: minY,
                      maxY: maxY,
                      bands: bands,
                      limits: limits,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < xLabels.length; i++)
              Expanded(
                child: Text(
                  xLabels[i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: i == 0
                      ? TextAlign.left
                      : i == xLabels.length - 1
                      ? TextAlign.right
                      : TextAlign.center,
                  style: const TextStyle(fontSize: 10, color: AppColors.muted),
                ),
              ),
          ],
        ),
      ],
    );
  }

  static String _formatAxisValue(double value) =>
      (value - value.round()).abs() < 0.05
      ? value.round().toString()
      : value.toStringAsFixed(1);
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({
    required this.color,
    required this.label,
    required this.line,
    this.dashed = false,
  });

  final Color color;
  final String label;
  final bool line;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (line)
          if (dashed)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 4; i++)
                  Container(
                    width: 3,
                    height: 2,
                    margin: const EdgeInsets.only(right: 1),
                    color: color,
                  ),
              ],
            )
          else
            Container(width: 15, height: 2, color: color)
        else
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.muted),
        ),
      ],
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.points,
    required this.timestamps,
    required this.rangeStart,
    required this.rangeEnd,
    required this.minY,
    required this.maxY,
    required this.bands,
    required this.limits,
  });

  final List<double> points;
  final List<DateTime> timestamps;
  final DateTime rangeStart;
  final DateTime rangeEnd;
  final double minY;
  final double maxY;
  final List<ChartBand> bands;
  final List<ChartLimit> limits;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    double y(double value) =>
        height - ((value - minY) / (maxY - minY)).clamp(0.0, 1.0) * height;

    for (final band in bands) {
      canvas.drawRect(
        Rect.fromLTRB(0, y(band.to), width, y(band.from)),
        Paint()..color = band.color,
      );
    }

    final grid = Paint()
      ..color = AppColors.outline
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final lineY = height * i / 4;
      canvas.drawLine(
        Offset.zero.translate(0, lineY),
        Offset(width, lineY),
        grid,
      );
    }

    final limitPaint = Paint()
      ..color = AppColors.chartLimitLine
      ..strokeWidth = 1.2;
    for (final limit in limits) {
      final lineY = y(limit.value);
      for (var x = 0.0; x < width; x += 8) {
        canvas.drawLine(Offset(x, lineY), Offset(x + 4, lineY), limitPaint);
      }
    }

    if (points.isEmpty) return;

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final point = Offset(_x(i, width), y(points[i]));
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    if (points.length > 1) {
      canvas.drawPath(
        path,
        Paint()
          ..color = AppColors.chartLine
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }

    final current = Offset(_x(points.length - 1, width), y(points.last));
    canvas.drawCircle(current, 7, Paint()..color = AppColors.surface);
    canvas.drawCircle(current, 4.5, Paint()..color = AppColors.chartEndDot);
  }

  double _x(int index, double width) {
    if (timestamps.length == points.length && rangeEnd.isAfter(rangeStart)) {
      final span = rangeEnd.difference(rangeStart).inMicroseconds;
      final elapsed = timestamps[index].difference(rangeStart).inMicroseconds;
      return (elapsed / span).clamp(0.0, 1.0) * width;
    }
    if (points.length <= 1) return width;
    return index * width / (points.length - 1);
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.points != points ||
      old.timestamps != timestamps ||
      old.rangeStart != rangeStart ||
      old.rangeEnd != rangeEnd ||
      old.minY != minY ||
      old.maxY != maxY ||
      old.bands != bands ||
      old.limits != limits;
}

class MiniBars extends StatelessWidget {
  const MiniBars({super.key, required this.values, this.height = 22});

  final List<int> values;
  final double height;

  @override
  Widget build(BuildContext context) {
    final peak = values.fold<int>(1, (m, v) => v > m ? v : m);
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final v in values)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.5),
                  child: Container(
                    height: 4 + (height - 4) * v / peak,
                    decoration: BoxDecoration(
                      color: v == peak ? AppColors.brand : AppColors.chartBar,
                      borderRadius: BorderRadius.circular(1.5),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
