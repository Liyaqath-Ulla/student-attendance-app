import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'attendance_screen.dart';
import 'dashboard_screen.dart';
import 'records_screen.dart';
import 'students_screen.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;

  static const _pages = [
    DashboardScreen(),
    AttendanceScreen(),
    StudentsScreen(),
    RecordsScreen(),
  ];
  static const _items = [
    (Icons.dashboard_rounded, 'Home'),
    (Icons.fact_check_rounded, 'Attendance'),
    (Icons.groups_rounded, 'Students'),
    (Icons.history_rounded, 'Records'),
  ];

  @override
  Widget build(BuildContext context) => Container(
        decoration: AppTheme.backdrop(Theme.of(context).brightness),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: KeyedSubtree(key: ValueKey(_i), child: _pages[_i]),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Glass(
                radius: 28,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var k = 0; k < _items.length; k++)
                      _NavItem(
                        icon: _items[k].$1,
                        label: _items[k].$2,
                        selected: k == _i,
                        onTap: () => setState(() => _i = k),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(horizontal: selected ? 16 : 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: selected
                ? const LinearGradient(colors: [AppTheme.violet, AppTheme.blue])
                : null,
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppTheme.violet.withValues(alpha: .5),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon,
                size: 22, color: selected ? Colors.white : Colors.white60),
            if (selected) ...[
              const SizedBox(width: 6),
              Text(label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
            ],
          ]),
        ),
      );
}