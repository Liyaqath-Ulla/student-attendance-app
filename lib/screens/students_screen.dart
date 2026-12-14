import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../data/db.dart';
import '../models/student.dart';
import '../providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_bar.dart';
import '../widgets/student_dialog.dart';
import '../widgets/ui.dart';

class StudentsScreen extends ConsumerWidget {
  const StudentsScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, Student s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${s.name}?'),
        content: const Text('Their attendance records will be deleted too.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await AppDb.deleteStudent(s.id);
      refreshData(ref);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final min = ref.watch(minProvider);
    final small = Theme.of(context).textTheme.bodySmall;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: const Text('Students',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showStudentDialog(context, ref),
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Student'),
      ),
      body: ref.watch(statsProvider).when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(onRetry: () => refreshData(ref)),
        data: (all) {
          if (all.isEmpty) return const StudentsEmpty();
          final shown = applyFilter(
              all, ref.watch(searchProvider), ref.watch(filterProvider), min);

          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: FilterBar(sections: sectionsOf(all)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('${shown.length} of ${all.length} students',
                    style: small),
              ),
            ),
            Expanded(
              child: shown.isEmpty
                  ? const Center(child: Text('No students match'))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
                      itemCount: shown.length,
                      separatorBuilder: (context, i) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final s = shown[i];
                        final c = s.total == 0
                            ? Theme.of(context).disabledColor
                            : AppTheme.statusColor(s.percent, min);
                        final sub =
                            'Roll ${s.roll}${s.section.isEmpty ? '' : ' • ${s.section}'}';
                        return Appear(
                          index: i,
                          child: Glass(
                            radius: 24,
                            padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
                            child: Row(spacing: 12, children: [
                              GradAvatar(s.name, size: 50),
                              Expanded(
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(s.name,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700)),
                                      Text(sub, style: small),
                                      const SizedBox(height: 10),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: LinearProgressIndicator(
                                          value: s.percent / 100,
                                          minHeight: 6,
                                          color: c,
                                          backgroundColor: c.withValues(alpha: .15),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                          s.total == 0
                                              ? 'No records yet'
                                              : '${s.present} present · ${s.absent} absent · ${s.percent.toStringAsFixed(1)}%',
                                          style: small),
                                    ]),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (v) => v == 'edit'
                                    ? showStudentDialog(context, ref, student: s)
                                    : _delete(context, ref, s),
                                itemBuilder: (context) => const [
                                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                                  PopupMenuItem(
                                      value: 'delete', child: Text('Delete')),
                                ],
                              ),
                            ]),
                          ),
                        );
                      },
                    ),
            ),
          ]);
        },
      ),
    );
  }
}