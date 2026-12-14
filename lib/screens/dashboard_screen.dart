import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/theme.dart';
import '../models/student.dart';
import '../providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/ui.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String get _greeting {
    final h = DateTime.now().hour;
    return h < 12 ? 'Good morning' : (h < 17 ? 'Good afternoon' : 'Good evening');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final min = ref.watch(minProvider);
    final rows =
        ref.watch(historyProvider).value ?? const <Map<String, Object?>>[];

    return SafeArea(
      child: ref.watch(statsProvider).when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(onRetry: () => refreshData(ref)),
        data: (students) {
          if (students.isEmpty) return const StudentsEmpty();

          final present = students.fold(0, (a, s) => a + s.present);
          final absent = students.fold(0, (a, s) => a + s.absent);
          final total = present + absent;
          final pct = total == 0 ? 0.0 : present * 100 / total;
          final low = students
              .where((s) => s.total > 0 && s.percent < min)
              .toList()
            ..sort((a, b) => a.percent.compareTo(b.percent));
          final top = (students.where((s) => s.total > 0 && s.percent >= min).toList()
                ..sort((a, b) => b.percent.compareTo(a.percent)))
              .take(3)
              .toList();

          return ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
            Appear(index: 0, child: _Header(greeting: _greeting)),
            const SizedBox(height: 20),
            Appear(
              index: 1,
              child: _Hero(
                  pct: pct, min: min, present: present, absent: absent, days: rows.length),
            ),
            const SizedBox(height: 16),
            Appear(
              index: 2,
              child: Row(spacing: 12, children: [
                _StatTile(Icons.groups_rounded, 'Students', '${students.length}',
                    AppTheme.violet),
                _StatTile(Icons.event_available_rounded, 'Days', '${rows.length}',
                    AppTheme.blue),
                _StatTile(Icons.warning_amber_rounded, 'At risk', '${low.length}',
                    low.isEmpty ? AppTheme.good : AppTheme.bad),
              ]),
            ),
            const SizedBox(height: 24),
            const _Title('Last 7 days'),
            Appear(index: 3, child: _WeekChart(rows: rows, min: min)),
            const SizedBox(height: 24),
            const _Title('Needs attention'),
            if (total == 0)
              const _Note('Mark attendance to see insights here.',
                  Icons.touch_app_rounded, AppTheme.blue)
            else if (low.isEmpty)
              _Note('Everyone is at or above $min%. Great work!',
                  Icons.celebration_rounded, AppTheme.good)
            else
              for (final s in low.take(5))
                _PersonTile(
                    s, AppTheme.bad, 'Attend ${s.needToAttend(min)} in a row to reach $min%'),
            if (top.isNotEmpty) ...[
              const SizedBox(height: 14),
              const _Title('Top performers'),
              for (final s in top)
                _PersonTile(s, AppTheme.good, '${s.present} of ${s.total} classes attended'),
            ],
          ]);
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.greeting});
  final String greeting;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(DateFormat('EEEE, d MMMM').format(DateTime.now()),
              style: t.bodyMedium),
          const SizedBox(height: 2),
          Text(greeting,
              style: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
        ]),
      ),
      Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(colors: [AppTheme.violet, AppTheme.blue]),
        ),
        child: const Icon(Icons.school_rounded, color: Colors.white),
      ),
    ]);
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
      );
}

class _Blob extends StatelessWidget {
  const _Blob(this.size, this.alpha);
  final double size, alpha;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            shape: BoxShape.circle, color: Colors.white.withValues(alpha: alpha)),
      );
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.pct,
    required this.min,
    required this.present,
    required this.absent,
    required this.days,
  });
  final double pct;
  final int min, present, absent, days;

  @override
  Widget build(BuildContext context) {
    final hasData = present + absent > 0;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [AppTheme.violet, AppTheme.blue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.violet.withValues(alpha: .4),
            blurRadius: 34,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(children: [
          const Positioned(right: -40, top: -40, child: _Blob(170, .10)),
          const Positioned(left: -30, bottom: -60, child: _Blob(150, .08)),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(children: [
              Row(spacing: 20, children: [
                Ring(
                  value: pct / 100,
                  color: Colors.white,
                  size: 116,
                  stroke: 12,
                  child: Text('${pct.toStringAsFixed(0)}%',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800)),
                ),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('OVERALL ATTENDANCE',
                        style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Text(
                      !hasData
                          ? 'Mark attendance to begin'
                          : (pct >= min ? "You're on track" : 'Below $min% minimum'),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800),
                    ),
                  ]),
                ),
              ]),
              const SizedBox(height: 20),
              Row(spacing: 10, children: [
                _Mini('Present', '$present'),
                _Mini('Absent', '$absent'),
                _Mini('Required', '$min%'),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  const _Mini(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .16),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: [
            Text(value,
                style: const TextStyle(
                    color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ]),
        ),
      );
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.icon, this.label, this.value, this.color);
  final IconData icon;
  final String label, value;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Glass(
          padding: const EdgeInsets.all(14),
          radius: 22,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: .16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(value,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      );
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.rows, required this.min});
  final List<Map<String, Object?>> rows;
  final int min;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const _Note('No attendance marked yet.', Icons.bar_chart_rounded,
          AppTheme.blue);
    }

    // Rows arrive newest first, so reverse the latest 7 for left-to-right order.
    final recent = rows.take(7).toList().reversed.toList();
    final labels = <String>[];
    final groups = <BarChartGroupData>[];

    for (var i = 0; i < recent.length; i++) {
      final p = (recent[i]['p'] as int?) ?? 0;
      final a = (recent[i]['ab'] as int?) ?? 0;
      final pct = p + a == 0 ? 0.0 : p * 100 / (p + a);
      final c = AppTheme.statusColor(pct, min);
      labels.add(DateFormat('E').format(DateTime.parse(recent[i]['date'] as String)));
      groups.add(BarChartGroupData(x: i, barRods: [
        BarChartRodData(
          toY: pct,
          width: 20,
          gradient: LinearGradient(
            colors: [c.withValues(alpha: .45), c],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
          borderRadius: BorderRadius.circular(8),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 100,
            color: Colors.white.withValues(alpha: .06),
          ),
        ),
      ]));
    }

    return Glass(
      padding: const EdgeInsets.fromLTRB(12, 22, 12, 8),
      child: SizedBox(
        height: 190,
        child: BarChart(BarChartData(
          minY: 0,
          maxY: 100,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: groups,
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (v, meta) {
                  final i = v.toInt();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(i >= 0 && i < labels.length ? labels[i] : '',
                        style: const TextStyle(fontSize: 11)),
                  );
                },
              ),
            ),
          ),
        )),
      ),
    );
  }
}

class _PersonTile extends StatelessWidget {
  const _PersonTile(this.s, this.color, this.subtitle);
  final Student s;
  final Color color;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Glass(
          padding: const EdgeInsets.all(14),
          radius: 22,
          child: Row(spacing: 14, children: [
            Ring(
              value: s.percent / 100,
              color: color,
              size: 54,
              stroke: 6,
              child: Text('${s.percent.round()}%',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
            ),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
          ]),
        ),
      );
}

class _Note extends StatelessWidget {
  const _Note(this.text, this.icon, this.color);
  final String text;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Glass(
        padding: const EdgeInsets.all(18),
        radius: 22,
        child: Row(spacing: 14, children: [
          Icon(icon, color: color),
          Expanded(child: Text(text)),
        ]),
      );
}