import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n.dart';
import '../models.dart';

const String _storageKey = 'gym_state_v1';

String dayKey(DateTime day) =>
    '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

DateTime dateOnly(DateTime day) => DateTime(day.year, day.month, day.day);

class GymStore extends ChangeNotifier {
  GymStore._(this._prefs, this.days, this.calorieGoal, this.waterGoal, this.lang, this.themeMode);

  final SharedPreferences _prefs;
  final Map<String, DayLog> days;
  int calorieGoal;
  int waterGoal;
  Lang lang;
  ThemeMode themeMode;
  int _counter = 0;

  static Future<GymStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) {
      final store = GymStore._(prefs, _seed(), 2200, 2500, Lang.ar, ThemeMode.light);
      await store._save();
      return store;
    }
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final days = <String, DayLog>{};
    (data['days'] as Map<String, dynamic>).forEach((key, value) {
      days[key] = DayLog.fromJson(value as Map<String, dynamic>);
    });
    return GymStore._(
      prefs,
      days,
      (data['calorieGoal'] as num?)?.toInt() ?? 2200,
      (data['waterGoal'] as num?)?.toInt() ?? 2500,
      Lang.values[(data['lang'] as num?)?.toInt() ?? 0],
      ThemeMode.values[(data['theme'] as num?)?.toInt() ?? 0],
    );
  }

  Future<void> _save() async {
    await _prefs.setString(
      _storageKey,
      jsonEncode(<String, dynamic>{
        'days': days.map((key, value) => MapEntry<String, dynamic>(key, value.toJson())),
        'calorieGoal': calorieGoal,
        'waterGoal': waterGoal,
        'lang': lang.index,
        'theme': themeMode.index,
      }),
    );
  }

  DayLog logFor(DateTime day) {
    final key = dayKey(day);
    return days.putIfAbsent(key, () => DayLog(day: dateOnly(day)));
  }

  DayLog get todayLog => logFor(DateTime.now());

  List<DayLog> get lastSeven {
    final today = dateOnly(DateTime.now());
    return List<DayLog>.generate(7, (i) => logFor(today.subtract(Duration(days: 6 - i))));
  }

  int get eatenToday => todayLog.eaten;
  int get burnedToday => todayLog.burned;
  int get waterToday => todayLog.waterMl;
  int get calorieLeft => calorieGoal - eatenToday;
  double get calorieProgress => calorieGoal == 0 ? 0 : eatenToday / calorieGoal;
  double get waterProgress => waterGoal == 0 ? 0 : waterToday / waterGoal;

  int get weekEatenAverage {
    final total = lastSeven.fold<int>(0, (sum, day) => sum + day.eaten);
    return (total / 7).round();
  }

  int get weekWaterAverage {
    final total = lastSeven.fold<int>(0, (sum, day) => sum + day.waterMl);
    return (total / 7).round();
  }

  Future<void> setLang(Lang value) async {
    lang = value;
    notifyListeners();
    await _save();
  }

  Future<void> toggleTheme() async {
    themeMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    await _save();
  }

  Future<void> addMeal(String name, int kcal, int type) async {
    _counter++;
    todayLog.meals.add(
      MealEntry(
        id: 'm${DateTime.now().microsecondsSinceEpoch}$_counter',
        name: name,
        kcal: kcal,
        type: type,
        time: DateTime.now(),
      ),
    );
    notifyListeners();
    await _save();
  }

  Future<void> removeMeal(String id) async {
    todayLog.meals.removeWhere((meal) => meal.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> addWater(int ml) async {
    final next = todayLog.waterMl + ml;
    todayLog.waterMl = next < 0 ? 0 : next;
    notifyListeners();
    await _save();
  }

  Future<void> setWater(int ml) async {
    todayLog.waterMl = ml < 0 ? 0 : ml;
    notifyListeners();
    await _save();
  }

  Future<void> addBurned(int kcal) async {
    todayLog.burned += kcal;
    notifyListeners();
    await _save();
  }

  Future<void> setGoals({int? calories, int? water}) async {
    if (calories != null) calorieGoal = calories;
    if (water != null) waterGoal = water;
    notifyListeners();
    await _save();
  }

  static Map<String, DayLog> _seed() {
    final today = dateOnly(DateTime.now());
    final data = <String, DayLog>{};
    const waterByDay = <int>[2400, 2100, 2750, 1800, 2500, 2250, 1500];
    const burnedByDay = <int>[420, 300, 520, 0, 380, 260, 180];
    const breakfasts = <List<String>>[
      <String>['فول وطعمية', 'شاي بلبن'],
      <String>['شوفان باللبن'],
      <String>['بيض مسلوق', 'جبنة بيضاء بالعيش'],
      <String>['فول وطعمية'],
      <String>['شوفان باللبن'],
      <String>['بيض مسلوق'],
      <String>['فول وطعمية', 'زبادي'],
    ];
    const lunches = <List<String>>[
      <String>['فراخ مشوية', 'رز بالخلطة'],
      <String>['مكرونة بشاميل'],
      <String>['كبدة إسكندراني'],
      <String>['سمك مشوي', 'سلطة خضرا'],
      <String>['فراخ مشوية', 'رز بالخلطة'],
      <String>['مكرونة بشاميل', 'سلطة خضرا'],
      <String>['فراخ مشوية'],
    ];
    const dinners = <List<String>>[
      <String>['جبنة بيضاء بالعيش', 'تفاحة'],
      <String>['زبادي', 'موزة'],
      <String>['فول وطعمية'],
      <String>['سلطة خضرا', 'بروتين شيك'],
      <String>['بيض مسلوق', 'تفاحة'],
      <String>['سمك مشوي'],
      <String>['زبادي', 'مكسرات'],
    ];

    var counter = 0;
    for (var i = 0; i < 7; i++) {
      final day = today.subtract(Duration(days: 6 - i));
      final log = DayLog(day: day, waterMl: waterByDay[i], burned: burnedByDay[i]);
      final grouped = <int, List<String>>{0: breakfasts[i], 1: lunches[i], 2: dinners[i]};
      grouped.forEach((type, names) {
        for (final name in names) {
          final food = kFoods.firstWhere(
            (item) => item.ar == name,
            orElse: () => const FoodItem('أكل', 'Food', 200, 'حصة', 'serving'),
          );
          counter++;
          log.meals.add(
            MealEntry(
              id: 'seed$counter',
              name: food.ar,
              kcal: food.kcal,
              type: type,
              time: day.add(Duration(hours: 9 + type * 5)),
            ),
          );
        }
      });
      data[dayKey(day)] = log;
    }
    return data;
  }
}
