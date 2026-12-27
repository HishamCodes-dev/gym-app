enum Lang { ar, en }

extension LangX on Lang {
  bool get rtl => this == Lang.ar;
  String get code => this == Lang.ar ? 'ar' : 'en';
}

class S {
  const S(this.lang);

  final Lang lang;

  String _t(String ar, String en) => lang == Lang.ar ? ar : en;

  String get appName => _t('جيم', 'Gym');
  String get tagline => _t('أكلك وتمرينك في مكان واحد', 'Food and training in one place');

  String get home => _t('الرئيسية', 'Home');
  String get addMeal => _t('وجبة', 'Meal');
  String get water => _t('الماء', 'Water');
  String get week => _t('الأسبوع', 'Week');

  String get caloriesEaten => _t('السعرات اللي أكلتها', 'Calories eaten');
  String get caloriesBurned => _t('السعرات اللي حرقته', 'Calories burned');
  String get goal => _t('الهدف', 'Goal');
  String get remaining => _t('متبقي', 'Left');
  String get over => _t('زيادة', 'Over');
  String get kcal => _t('سعرة', 'kcal');
  String get today => _t('النهاردة', 'Today');
  String ofGoal(int v) => _t('من $v', 'of $v');

  String get addWater => _t('زوّد ماء', 'Add water');
  String get glass => _t('كوباية', 'Glass');
  String get bottle => _t('زجاجة', 'Bottle');
  String get waterGoal => _t('هدف الماء اليومي', 'Daily water goal');
  String glasses(int n) => _t('$n كوباية', '$n glasses');
  String get history => _t('آخر ٧ أيام', 'Last 7 days');
  String get waterDone => _t('شربت كفايتك النهاردة', 'Goal reached today');

  String get searchFood => _t('دوّر على أكل', 'Search food');
  String get builtInFoods => _t('أكل شائع', 'Common foods');
  String get manualEntry => _t('إدخال يدوي', 'Manual entry');
  String get foodName => _t('اسم الأكل', 'Food name');
  String get calories => _t('السعرات', 'Calories');
  String get add => _t('إضافة', 'Add');
  String get added => _t('تمت الإضافة', 'Added');
  String get mealType => _t('الوجبة', 'Meal');
  String get breakfast => _t('فطار', 'Breakfast');
  String get lunch => _t('غدا', 'Lunch');
  String get dinner => _t('عشا', 'Dinner');
  String get snack => _t('سناك', 'Snack');
  String get todaysMeals => _t('وجبات النهاردة', "Today's meals");
  String get noMeals => _t('لسه مسجلتش وجبات النهاردة', 'No meals logged today');
  String get noResults => _t('مفيش نتايج', 'No results');
  String get emptyName => _t('اكتب اسم الأكل الأول', 'Enter a food name first');
  String get emptyCalories => _t('اكتب سعرات صحيحة', 'Enter valid calories');

  String get weekSummary => _t('ملخص الأسبوع', 'Week summary');
  String get caloriesChart => _t('السعرات على مدار الأسبوع', 'Calories over the week');
  String get waterChart => _t('الماء على مدار الأسبوع', 'Water over the week');
  String get average => _t('المتوسط', 'Average');
  String get dailyGoal => _t('الهدف اليومي', 'Daily goal');
  String get editGoal => _t('عدّل الهدف', 'Edit goal');
  String get save => _t('حفظ', 'Save');
  String get cancel => _t('إلغاء', 'Cancel');
  String get logWorkout => _t('سجّل تمرين', 'Log workout');
  String get workoutDone => _t('تمرين اتسجل', 'Workout logged');
  String get burnedLabel => _t('حرق', 'Burned');
  String get quickActions => _t('إضافة سريعة', 'Quick add');
  String get nothingYet => _t('ابدأ وسجّل أول وجبة', 'Start by logging a meal');
  String get language => _t('اللغة', 'Language');
  String get darkMode => _t('الوضع الليلي', 'Dark mode');
  String get weeklyTotals => _t('إجمالي الأسبوع', 'Week total');
  String get underGoal => _t('تحت الهدف', 'Under goal');
  String get aboveGoal => _t('فوق الهدف', 'Above goal');
}
