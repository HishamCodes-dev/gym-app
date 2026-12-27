import 'l10n.dart';

class MealEntry {
  MealEntry({
    required this.id,
    required this.name,
    required this.kcal,
    required this.type,
    required this.time,
  });

  final String id;
  final String name;
  final int kcal;
  final int type;
  final DateTime time;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'kcal': kcal,
        'type': type,
        'time': time.toIso8601String(),
      };

  factory MealEntry.fromJson(Map<String, dynamic> json) => MealEntry(
        id: json['id'] as String,
        name: json['name'] as String,
        kcal: (json['kcal'] as num).toInt(),
        type: (json['type'] as num).toInt(),
        time: DateTime.parse(json['time'] as String),
      );
}

class DayLog {
  DayLog({
    required this.day,
    List<MealEntry>? meals,
    this.waterMl = 0,
    this.burned = 0,
  }) : meals = meals ?? <MealEntry>[];

  final DateTime day;
  final List<MealEntry> meals;
  int waterMl;
  int burned;

  int get eaten => meals.fold<int>(0, (sum, meal) => sum + meal.kcal);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'day': day.toIso8601String(),
        'meals': meals.map((e) => e.toJson()).toList(),
        'water': waterMl,
        'burned': burned,
      };

  factory DayLog.fromJson(Map<String, dynamic> json) => DayLog(
        day: DateTime.parse(json['day'] as String),
        meals: (json['meals'] as List<dynamic>)
            .map((e) => MealEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        waterMl: (json['water'] as num?)?.toInt() ?? 0,
        burned: (json['burned'] as num?)?.toInt() ?? 0,
      );
}

class FoodItem {
  const FoodItem(this.ar, this.en, this.kcal, this.servingAr, this.servingEn);

  final String ar;
  final String en;
  final int kcal;
  final String servingAr;
  final String servingEn;

  String name(Lang lang) => lang == Lang.ar ? ar : en;
  String serving(Lang lang) => lang == Lang.ar ? servingAr : servingEn;
}

const List<FoodItem> kFoods = <FoodItem>[
  FoodItem('فول وطعمية', 'Foul and falafel', 420, 'طبق', 'plate'),
  FoodItem('جبنة بيضاء بالعيش', 'White cheese and bread', 300, 'طبق', 'plate'),
  FoodItem('بيض مسلوق', 'Boiled eggs', 155, 'بيضتين', '2 eggs'),
  FoodItem('شوفان باللبن', 'Oats with milk', 350, 'طبق', 'bowl'),
  FoodItem('فراخ مشوية', 'Grilled chicken', 320, 'صدر', 'breast'),
  FoodItem('رز بالخلطة', 'Mixed rice', 450, 'طبق', 'plate'),
  FoodItem('كبدة إسكندراني', 'Alexandrian liver', 480, 'ساندوتش', 'sandwich'),
  FoodItem('سمك مشوي', 'Grilled fish', 280, 'قطعة', 'fillet'),
  FoodItem('مكرونة بشاميل', 'Pasta béchamel', 600, 'طبق', 'plate'),
  FoodItem('سلطة خضرا', 'Green salad', 120, 'طبق', 'bowl'),
  FoodItem('زبادي', 'Yogurt', 120, 'علبة', 'cup'),
  FoodItem('تفاحة', 'Apple', 95, 'حبة', 'piece'),
  FoodItem('موزة', 'Banana', 105, 'حبة', 'piece'),
  FoodItem('مكسرات', 'Mixed nuts', 200, 'حفنة', 'handful'),
  FoodItem('قهوة سادة', 'Black coffee', 5, 'كوب', 'cup'),
  FoodItem('بروتين شيك', 'Protein shake', 180, 'سكوب', 'scoop'),
];
