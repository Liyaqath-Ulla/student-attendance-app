import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/theme.dart';
import '../models/student.dart';
import '../providers.dart';
import '../widgets/empty_state.dart';

class RecordsScreen extends ConsumerWidget {
  const RecordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final min = ref.watch(minProvider);
    final students = ref.watch(statsProvider).value ?? const <Student>[];
    final total = students.fold(0, (a, s) => a + s.total);
    final present = students.fold(0, (a, s) => a + s.present);
    final pct = total == 0 ? 0.0 : present * 100 / total;
    final low = students.where((s) => s.total > 0 && s.percent < min).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Records')),
      body: ref.watch(historyProvider).when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(onRetry: () => refreshData(ref)),
        data: (rows) {
          if (rows.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No attendance marked yet.\nTake attendance from the Attendance tab.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView(padding: const EdgeInsets.all(20), children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  colors: [AppTheme.violet, AppTheme.blue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Overall attendance',
                    style: TextStyle(color: Colors.white70)),
                Text('${pct.toStringAsFixed(1)}%',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w800)),
                Text(
                    '${rows.length} days recorded · $low of ${students.length} students below $min%',
                    style: const TextStyle(color: Colors.white)),
              ]),
            ),
            const SizedBox(height: 20),
            Text('Date-wise records',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final r in rows) _dayCard(context, r, min),
          ]);
        },
      ),
    );
  }

  Widget _dayCard(BuildContext context, Map<String, Object?> r, int min) {
    final date = r['date'] as String;
    final p = (r['p'] as int?) ?? 0;
    final a = (r['ab'] as int?) ?? 0;
    final pct = p + a == 0 ? 0.0 : p * 100 / (p + a);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          onTap: () => showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (_) => _DaySheet(date: date),
          ),
          title: Text(DateFormat('EEEE, d MMM yyyy').format(DateTime.parse(date))),
          subtitle: Text('$p present · $a absent'),
          trailing: Text('${pct.toStringAsFixed(0)}%',
              style: TextStyle(
                  color: AppTheme.statusColor(pct, min),
                  fontSize: 18,
                  fontWeight: FontWeight.w800)),
        ),
      ),
    );
  }
}

class _DaySheet extends ConsumerWidget {
  const _DaySheet({required this.date});
  final String date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final students = ref.watch(statsProvider).value ?? const <Student>[];
    final day = ref.watch(dayProvider(date)).value ?? const <int, String>{};

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .65,
      child: Column(children: [
        Text(DateFormat('EEEE, d MMM yyyy').format(DateTime.parse(date)),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text('To change a record, pick this date in the Attendance tab',
            style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            itemCount: students.length,
            itemBuilder: (_, i) {
              final s = students[i];
              final st = day[s.id];
              final c = st == 'Present'
                  ? AppTheme.good
                  : (st == 'Absent' ? AppTheme.bad : Theme.of(context).disabledColor);
              return ListTile(
                dense: true,
                leading: Icon(
                    st == 'Present'
                        ? Icons.check_circle
                        : (st == 'Absent' ? Icons.cancel : Icons.remove_circle_outline),
                    color: c),
                title: Text(s.name),
                subtitle: Text('Roll ${s.roll}'),
                trailing: Text(st ?? 'Not marked',
                    style: TextStyle(color: c, fontWeight: FontWeight.w600)),
              );
            },
          ),
        ),
      ]),
    );
  }
}