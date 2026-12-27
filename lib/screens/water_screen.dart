import 'package:flutter/material.dart';

import '../data/store.dart';
import '../date_fmt.dart';
import '../l10n.dart';
import '../widgets/common.dart';

class WaterScreen extends StatelessWidget {
  const WaterScreen({super.key, required this.store});

  final GymStore store;

  @override
  Widget build(BuildContext context) {
    final s = S(store.lang);
    final dates = Dates(store.lang);
    final scheme = Theme.of(context).colorScheme;
    const glass = 250;
    final goalGlasses = (store.waterGoal / glass).round().clamp(4, 16);
    final filled = (store.waterToday / glass).floor().clamp(0, goalGlasses);
    final week = store.lastSeven;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
        children: <Widget>[
          Text(s.water, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 2),
          Text(
            s.waterGoal,
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          SectionCard(
            child: Row(
              children: <Widget>[
                ProgressRing(
                  progress: store.waterProgress,
                  size: 108,
                  stroke: 10,
                  color: const Color(0xFF3D9BE8),
                  label: '${(store.waterProgress * 100).round()}%',
                  caption: s.today,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${store.waterToday} مل',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.ofGoal(store.waterGoal),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        store.waterToday >= store.waterGoal
                            ? s.waterDone
                            : s.glasses(filled),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: scheme.primary,
                        ),
                      ),
                    ],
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
                Text(s.addWater, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    for (var i = 0; i < goalGlasses; i++)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => store.setWater((i + 1) * glass),
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(
                              end: i == goalGlasses - 1 ? 0 : 4,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              height: 46,
                              decoration: BoxDecoration(
                                color: i < filled
                                    ? const Color(0xFF3D9BE8)
                                    : scheme.surfaceContainerHighest.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: i < filled
                                      ? const Color(0xFF3D9BE8)
                                      : scheme.outlineVariant,
                                ),
                              ),
                              child: Icon(
                                Icons.water_drop_rounded,
                                size: 14,
                                color: i < filled ? Colors.white : scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => store.addWater(-glass),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text('- $glass', style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => store.addWater(glass),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text('+ $glass (${s.glass})',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => store.addWater(500),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: scheme.primaryContainer,
                          foregroundColor: scheme.onPrimaryContainer,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text('+ 500 (${s.bottle})',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(s.history, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                for (final day in week) ...<Widget>[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: <Widget>[
                        SizedBox(
                          width: 54,
                          child: Text(
                            dates.weekday(day.day),
                            style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
                          ),
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: (day.waterMl / store.waterGoal).clamp(0, 1),
                              minHeight: 7,
                              backgroundColor: scheme.surfaceContainerHighest,
                              color: const Color(0xFF3D9BE8),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 52,
                          child: Text(
                            '${day.waterMl}',
                            textAlign: TextAlign.end,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
