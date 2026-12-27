import 'package:flutter/material.dart';

import '../data/store.dart';
import '../date_fmt.dart';
import '../l10n.dart';
import '../models.dart';
import '../widgets/common.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.store,
    required this.onAddMeal,
    required this.onOpenWater,
  });

  final GymStore store;
  final VoidCallback onAddMeal;
  final VoidCallback onOpenWater;

  @override
  Widget build(BuildContext context) {
    final s = S(store.lang);
    final dates = Dates(store.lang);
    final scheme = Theme.of(context).colorScheme;
    final meals = store.todayLog.meals;
    final left = store.calorieLeft;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(s.appName, style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 2),
                    Text(
                      dates.long(DateTime.now()),
                      style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              HeaderButtons(
                dark: store.themeMode == ThemeMode.dark,
                onTheme: store.toggleTheme,
                onLang: () => store.setLang(store.lang == Lang.ar ? Lang.en : Lang.ar),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SectionCard(
            child: Row(
              children: <Widget>[
                ProgressRing(
                  progress: store.calorieProgress,
                  size: 112,
                  stroke: 10,
                  label: '${store.eatenToday}',
                  caption: s.ofGoal(store.calorieGoal),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(s.caloriesEaten, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          Text(
                            '${left.abs()}',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${s.kcal} ${left >= 0 ? s.remaining : s.over}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: store.calorieProgress.clamp(0, 1),
                          minHeight: 6,
                          backgroundColor: scheme.surfaceContainerHighest,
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
          Row(
            children: <Widget>[
              Expanded(
                child: StatCard(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: const Color(0xFFE8763D),
                  value: '${store.burnedToday}',
                  label: '${s.caloriesBurned} · ${s.kcal}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.water_drop_rounded,
                  iconColor: const Color(0xFF3D9BE8),
                  value: '${store.waterToday} مل',
                  label: '${s.water} · ${s.dailyGoal} ${store.waterGoal}',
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
                    Icon(Icons.water_drop_outlined, size: 18, color: scheme.primary),
                    const SizedBox(width: 8),
                    Text(s.addWater, style: Theme.of(context).textTheme.titleMedium),
                    const Spacer(),
                    Text(
                      s.glasses((store.waterToday / 250).round()),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    _QuickWater(label: '+250', onTap: () => store.addWater(250)),
                    const SizedBox(width: 8),
                    _QuickWater(label: '+500', onTap: () => store.addWater(500)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onOpenWater,
                        icon: const Icon(Icons.tune_rounded, size: 16),
                        label: Text(s.water, style: const TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Text(s.todaysMeals, style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              TextButton.icon(
                onPressed: onAddMeal,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: Text(s.addMeal, style: const TextStyle(fontSize: 12)),
              ),
            ],
          ),
          if (meals.isEmpty)
            SectionCard(
              padding: const EdgeInsets.symmetric(vertical: 22),
              child: Center(
                child: Text(
                  s.noMeals,
                  style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
                ),
              ),
            )
          else
            for (final meal in meals) ...<Widget>[
              _MealTile(meal: meal, s: s, dates: dates, onDelete: () => store.removeMeal(meal.id)),
              const SizedBox(height: 8),
            ],
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => store.addBurned(250),
                  icon: const Icon(Icons.fitness_center_rounded, size: 18),
                  label: Text(s.logWorkout, style: const TextStyle(fontSize: 12.5)),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickWater extends StatelessWidget {
  const _QuickWater({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
    );
  }
}

class _MealTile extends StatelessWidget {
  const _MealTile({
    required this.meal,
    required this.s,
    required this.dates,
    required this.onDelete,
  });

  final MealEntry meal;
  final S s;
  final Dates dates;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final icons = <IconData>[
      Icons.free_breakfast_rounded,
      Icons.lunch_dining_rounded,
      Icons.dinner_dining_rounded,
      Icons.cookie_rounded,
    ];
    final labels = <String>[s.breakfast, s.lunch, s.dinner, s.snack];
    return SectionCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icons[meal.type], size: 18, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  meal.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  '${labels[meal.type]} · ${dates.clock(meal.time)}',
                  style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Text(
            '${meal.kcal}',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: scheme.primary),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: onDelete,
            iconSize: 16,
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.close_rounded, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
