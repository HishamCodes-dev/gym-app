import 'package:flutter/material.dart';

import '../data/store.dart';
import '../l10n.dart';
import '../models.dart';
import '../widgets/common.dart';

class AddMealScreen extends StatefulWidget {
  const AddMealScreen({super.key, required this.store, this.embedded = false});

  final GymStore store;
  final bool embedded;

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  final TextEditingController _search = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _kcal = TextEditingController();
  int _type = 0;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    _name.dispose();
    _kcal.dispose();
    super.dispose();
  }

  void _add(String name, int kcal) {
    widget.store.addMeal(name, kcal, _type);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${S(widget.store.lang).added} · $name')),
    );
  }

  void _addManual() {
    final s = S(widget.store.lang);
    final name = _name.text.trim();
    final kcal = int.tryParse(_kcal.text.trim());
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.emptyName)));
      return;
    }
    if (kcal == null || kcal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.emptyCalories)));
      return;
    }
    _add(name, kcal);
    _name.clear();
    _kcal.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = S(widget.store.lang);
    final scheme = Theme.of(context).colorScheme;
    final query = _query.trim();
    final foods = query.isEmpty
        ? kFoods
        : kFoods
            .where((food) => food.ar.contains(query) || food.en.toLowerCase().contains(query.toLowerCase()))
            .toList();

    final content = ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: <Widget>[
        if (widget.embedded) ...<Widget>[
          Text(s.addMeal, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 2),
          Text(
            s.tagline,
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
        ],
        TextField(
          controller: _search,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            hintText: s.searchFood,
            prefixIcon: Icon(Icons.search_rounded, color: scheme.onSurfaceVariant),
          ),
          style: const TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          children: <Widget>[
            for (var i = 0; i < 4; i++)
              ChoiceChip(
                label: Text(<String>[s.breakfast, s.lunch, s.dinner, s.snack][i]),
                selected: _type == i,
                onSelected: (_) => setState(() => _type = i),
              ),
          ],
        ),
        const SizedBox(height: 10),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(Icons.edit_note_rounded, size: 18, color: scheme.primary),
                  const SizedBox(width: 8),
                  Text(s.manualEntry, style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _name,
                decoration: InputDecoration(hintText: s.foodName),
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _kcal,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(hintText: '${s.calories} (${s.kcal})'),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: _addManual,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(s.add, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Text(s.builtInFoods, style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            Text(
              '${foods.length}',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (foods.isEmpty)
          SectionCard(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                s.noResults,
                style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
              ),
            ),
          )
        else
          for (final food in foods)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SectionCard(
                padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            food.name(widget.store.lang),
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${food.serving(widget.store.lang)} · ${food.kcal} ${s.kcal}',
                            style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _add(food.name(widget.store.lang), food.kcal),
                      icon: Icon(Icons.add_circle_rounded, color: scheme.primary),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );

    if (widget.embedded) return SafeArea(child: content);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.addMeal),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: content,
    );
  }
}
