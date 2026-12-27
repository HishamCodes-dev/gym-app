import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/store.dart';
import '../date_fmt.dart';
import '../l10n.dart';
import '../widgets/common.dart';

class WeekScreen extends StatelessWidget {
  const WeekScreen({super.key, required this.store});

  final GymStore store;

  @override
  Widget build(BuildContext context) {
    final s = S(store.lang);
    final dates = Dates(store.lang);
    final scheme = Theme.of(context).colorScheme;
    final week = store.lastSeven;
    final labels = week.map((day) => dates.weekday(day.day)).toList();
    final eaten = week.map((day) => day.eaten).toList();
    final water = week.map((day) => day.waterMl).toList();
    final burned = week.map((day) => day.burned).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
        children: <Widget>[
          Text(s.weekSummary, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 2),
          Text(
            s.history,
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Expanded(
                child: StatCard(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: const Color(0xFFE8763D),
                  value: '${store.weekEatenAverage}',
                  label: '${s.average} · ${s.kcal}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.water_drop_rounded,
                  iconColor: const Color(0xFF3D9BE8),
                  value: '${store.weekWaterAverage} مل',
                  label: '${s.average} · ${s.water}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.fitness_center_rounded,
                  iconColor: const Color(0xFF7BC4A8),
                  value: '${burned.fold<int>(0, (a, b) => a + b)}',
                  label: '${s.burnedLabel} · ${s.weeklyTotals}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(s.caloriesChart, style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${s.dailyGoal}: ${store.calorieGoal} ${s.kcal}',
                  style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 150,
                  child: CustomPaint(
                    painter: _BarChartPainter(
                      values: eaten,
                      labels: labels,
                      goal: store.calorieGoal,
                      color: scheme.primary,
                      trackColor: scheme.surfaceContainerHighest,
                      textColor: scheme.onSurfaceVariant,
                      goalColor: const Color(0xFFE8763D),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(s.waterChart, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  '${s.dailyGoal}: ${store.waterGoal} مل',
                  style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 150,
                  child: CustomPaint(
                    painter: _BarChartPainter(
                      values: water,
                      labels: labels,
                      goal: store.waterGoal,
                      color: const Color(0xFF3D9BE8),
                      trackColor: scheme.surfaceContainerHighest,
                      textColor: scheme.onSurfaceVariant,
                      goalColor: scheme.outline,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter({
    required this.values,
    required this.labels,
    required this.goal,
    required this.color,
    required this.trackColor,
    required this.textColor,
    required this.goalColor,
  });

  final List<int> values;
  final List<String> labels;
  final int goal;
  final Color color;
  final Color trackColor;
  final Color textColor;
  final Color goalColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final maxValue = math.max(goal, values.reduce(math.max)).toDouble();
    const labelHeight = 18.0;
    final chartHeight = size.height - labelHeight;
    final slot = size.width / values.length;
    final barWidth = math.min(16.0, slot * 0.42);

    final goalY = chartHeight - (goal / maxValue) * (chartHeight - 14);
    final dashPaint = Paint()
      ..color = goalColor.withValues(alpha: 0.8)
      ..strokeWidth = 1.2;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, goalY), Offset(x + 5, goalY), dashPaint);
      x += 10;
    }

    for (var i = 0; i < values.length; i++) {
      final height = values[i] == 0 ? 4.0 : (values[i] / maxValue) * (chartHeight - 14);
      final centerX = size.width - (slot * i + slot / 2);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - barWidth / 2, chartHeight - height, barWidth, height),
        const Radius.circular(5),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = values[i] == 0
              ? trackColor
              : (i == values.length - 1 ? color : color.withValues(alpha: 0.55)),
      );

      final label = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            fontSize: 9.5,
            color: textColor,
            fontWeight: FontWeight.w700,
            fontFamily: 'Almarai',
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      label.paint(canvas, Offset(centerX - label.width / 2, chartHeight + 4));
    }
  }

  @override
  bool shouldRepaint(_BarChartPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}
