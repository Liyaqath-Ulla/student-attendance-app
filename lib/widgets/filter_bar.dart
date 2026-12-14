import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/student.dart';
import '../providers.dart';

List<String> sectionsOf(List<Student> all) =>
    ({for (final s in all) if (s.section.isNotEmpty) s.section}.toList()..sort());

List<Student> applyFilter(
    List<Student> all, String query, String filter, int min) {
  final q = query.trim().toLowerCase();
  return all.where((s) {
    final okQuery = q.isEmpty ||
        s.name.toLowerCase().contains(q) ||
        s.roll.toLowerCase().contains(q);
    final okFilter = switch (filter) {
      'All' => true,
      'Low' => s.total > 0 && s.percent < min,
      _ => s.section == filter,
    };
    return okQuery && okFilter;
  }).toList();
}

class FilterBar extends ConsumerStatefulWidget {
  const FilterBar({super.key, required this.sections});
  final List<String> sections;

  @override
  ConsumerState<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends ConsumerState<FilterBar> {
  late final TextEditingController _c;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: ref.read(searchProvider));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(filterProvider);
    final min = ref.watch(minProvider);
    return Column(children: [
      TextField(
        controller: _c,
        onChanged: ref.read(searchProvider.notifier).set,
        decoration: InputDecoration(
          hintText: 'Search name or roll number',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          isDense: true,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none),
        ),
      ),
      const SizedBox(height: 8),
      SizedBox(
        height: 40,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final f in ['All', 'Low', ...widget.sections])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(f == 'Low' ? 'Below $min%' : f),
                selected: filter == f,
                onSelected: (_) => ref.read(filterProvider.notifier).set(f),
              ),
            ),
        ]),
      ),
    ]);
  }
}