# جيم (Gym) — portfolio app note

**What it does.** A calorie and water tracker in Arabic (RTL) with a full English mode.
Dashboard with calories eaten against a daily goal (ring + remaining), calories burned,
a water counter with +250/+500 quick buttons and today's meals; add-meal screen with a
searchable built-in food list (16 Egyptian foods with calories), meal type chips and a
manual calories entry; water screen with a glass-by-glass grid, quick add and a 7-day
history; weekly screen with calories and water charts over the last seven days and
averages. Light and dark themes, teal accent #0E7C86.
Everything is stored locally with shared_preferences — no backend, no network.

**Stack.** Flutter 3.50 / Dart 3.14, Material 3, ChangeNotifier state (no state package),
shared_preferences for local JSON persistence, flutter_localizations for Arabic RTL,
Almarai bundled as the UI font, CustomPainter for the ring and both charts.
`flutter analyze` → No issues found. Golden tests render the screenshots.

## Screenshots

| Dashboard, light | Add meal, light |
| --- | --- |
| <img src="screenshots/gym-dashboard-light.png" width="230" alt="Dashboard, light theme"> | <img src="screenshots/gym-add-meal-light.png" width="230" alt="Add meal screen, light theme"> |

| Water, dark | Weekly charts, dark |
| --- | --- |
| <img src="screenshots/gym-water-dark.png" width="230" alt="Water screen, dark theme"> | <img src="screenshots/gym-week-dark.png" width="230" alt="Weekly charts, dark theme"> |

**How to run.** Open the folder in Android Studio (or `flutter pub get` then
`flutter run`). Regenerate the screenshots with `flutter test --update-goldens`.

**نبذة للعرض.** تطبيق متابعة أكل وتمرين: حساب السعرات مقابل هدفك اليومي، تسجيل الوجبات
من قائمة أكل جاهزة أو بإدخال يدوي، عداد ماء بكوباية بكوباية، وإحصائيات أسبوعية للسعرات
والماء. واجهة عربية بالكامل مع وضع ليلي، والبيانات محفوظة على الجهاز.
