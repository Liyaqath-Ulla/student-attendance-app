import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/theme.dart';
import '../data/db.dart';
import '../models/student.dart';
import '../providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_bar.dart';
import '../widgets/ui.dart';

class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(dateProvider);
    final key = dateKey(date);
    final min = ref.watch(minProvider);
    final day = ref.watch(dayProvider(key)).value ?? const <int, String>{};

    void setDate(DateTime d) => ref.read(dateProvider.notifier).set(d);

    Future<void> pick() async {
      final d = await showDatePicker(
        context: context,
        initialDate: date,
        firstDate: DateTime(2020),
        lastDate: DateTime.now(),
      );
      if (d != null) setDate(d);
    }

    Future<void> markAll(String status) async {
      await AppDb.markAll(key, status);
      refreshData(ref);
    }

    Future<void> mark(Student s, String status) async {
      if (day[s.id] == status) {
        await AppDb.clear(s.id, key);
      } else {
        await AppDb.mark(s.id, key, status);
      }
      refreshData(ref);
    }

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Attendance',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          Text(DateFormat('EEEE, d MMMM yyyy').format(date),
              style: Theme.of(context).textTheme.bodySmall),
        ]),
        actions: [
          IconButton(
              onPressed: pick,
              tooltip: 'Pick a date',
              icon: const Icon(Icons.calendar_month_rounded)),
          PopupMenuButton<String>(
            icon: const Icon(Icons.checklist_rounded),
            tooltip: 'Mark everyone',
            onSelected: markAll,
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'Present', child: Text('Mark all present')),
              PopupMenuItem(value: 'Absent', child: Text('Mark all absent')),
            ],
          ),
        ],
      ),
      body: ref.watch(statsProvider).when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(onRetry: () => refreshData(ref)),
        data: (all) {
          if (all.isEmpty) return const StudentsEmpty();
          final shown = applyFilter(
              all, ref.watch(searchProvider), ref.watch(filterProvider), min);
          final p = day.values.where((v) => v == 'Present').length;
          final a = day.values.where((v) => v == 'Absent').length;
          final today = DateTime.now();

          return Column(children: [
            // Date strip: today on the right, scroll left for earlier days.
            SizedBox(
              height: 74,
              child: ListView.builder(
                reverse: true,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: 30,
                itemBuilder: (context, i) {
                  final d = DateTime(today.year, today.month, today.day - i);
                  final sel = dateKey(d) == key;
                  final muted =
                      Theme.of(context).colorScheme.onSurface.withValues(alpha: .65);
                  return GestureDetector(
                    onTap: () => setDate(d),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 56,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: sel
                            ? const LinearGradient(
                                colors: [AppTheme.violet, AppTheme.blue],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight)
                            : null,
                        color: sel ? null : Colors.white.withValues(alpha: .06),
                        border: sel
                            ? null
                            : Border.all(color: Colors.white.withValues(alpha: .10)),
                        boxShadow: sel
                            ? [
                                BoxShadow(
                                  color: AppTheme.violet.withValues(alpha: .45),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(DateFormat('E').format(d).toUpperCase(),
                                style: TextStyle(
                                    fontSize: 11,
                                    letterSpacing: 1,
                                    fontWeight: FontWeight.w600,
                                    color: sel ? Colors.white70 : muted)),
                            const SizedBox(height: 4),
                            Text('${d.day}',
                                style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: sel ? Colors.white : null)),
                          ]),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Glass(
                radius: 24,
                padding: const EdgeInsets.all(14),
                child: Row(spacing: 16, children: [
                  Ring(
                    value: all.isEmpty ? 0 : (p + a) / all.length,
                    color: AppTheme.violet,
                    size: 66,
                    stroke: 7,
                    child: Text('${p + a}/${all.length}',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w800)),
                  ),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(spacing: 8, children: [
                        _Pill('Present', p, AppTheme.good),
                        _Pill('Absent', a, AppTheme.bad),
                        _Pill('Left', all.length - p - a, AppTheme.blue),
                      ]),
                      const SizedBox(height: 8),
                      FilledButton.tonalIcon(
                        onPressed: () => markAll('Present'),
                        style: FilledButton.styleFrom(
                            visualDensity: VisualDensity.compact),
                        icon: const Icon(Icons.done_all_rounded, size: 18),
                        label: const Text('Mark all present'),
                      ),
                    ]),
                  ),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: FilterBar(sections: sectionsOf(all)),
            ),
            Expanded(
              child: shown.isEmpty
                  ? const Center(child: Text('No students match'))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
                      itemCount: shown.length,
                      separatorBuilder: (context, i) => const SizedBox(height: 12),
                      itemBuilder: (context, i) => Appear(
                        index: i,
                        child: _StudentTile(
                          s: shown[i],
                          min: min,
                          current: day[shown[i].id],
                          onMark: (st) => mark(shown[i], st),
                        ),
                      ),
                    ),
            ),
          ]);
        },
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.label, this.value, this.color);
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(children: [
            Text('$value',
                style: TextStyle(
                    color: color, fontSize: 16, fontWeight: FontWeight.w800)),
            Text(label, style: const TextStyle(fontSize: 10)),
          ]),
        ),
      );
}

class _StudentTile extends StatelessWidget {
  const _StudentTile({
    required this.s,
    required this.min,
    required this.current,
    required this.onMark,
  });
  final Student s;
  final int min;
  final String? current;
  final void Function(String) onMark;

  @override
  Widget build(BuildContext context) {
    final c = s.total == 0
        ? Theme.of(context).disabledColor
        : AppTheme.statusColor(s.percent, min);
    final sub = 'Roll ${s.roll}${s.section.isEmpty ? '' : ' • ${s.section}'}';

    return Glass(
      radius: 24,
      padding: const EdgeInsets.all(14),
      child: Column(children: [
        Row(spacing: 12, children: [
          GradAvatar(s.name),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              Text(sub, style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
          Ring(
            value: s.percent / 100,
            color: c,
            size: 46,
            stroke: 5,
            child: Text(s.total == 0 ? '--' : '${s.percent.round()}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
          ),
        ]),
        const SizedBox(height: 14),
        Row(spacing: 10, children: [
          _StatusButton('Present', Icons.check_circle_rounded, AppTheme.good,
              const Color(0xFF1FB57A), current == 'Present', () => onMark('Present')),
          _StatusButton('Absent', Icons.cancel_rounded, AppTheme.bad,
              const Color(0xFFE23D5E), current == 'Absent', () => onMark('Absent')),
        ]),
      ]),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton(
      this.label, this.icon, this.color, this.dark, this.selected, this.onTap);
  final String label;
  final IconData icon;
  final Color color, dark;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: selected ? LinearGradient(colors: [color, dark]) : null,
              color: selected ? null : color.withValues(alpha: .10),
              border: selected ? null : Border.all(color: color.withValues(alpha: .35)),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: .45),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                Icon(icon, size: 19, color: selected ? Colors.white : color),
                Text(label,
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : color)),
              ],
            ),
          ),
        ),
      );
}