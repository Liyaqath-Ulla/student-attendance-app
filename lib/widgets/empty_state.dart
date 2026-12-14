import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../data/db.dart';
import '../providers.dart';
import 'student_dialog.dart';
import 'ui.dart';

class StudentsEmpty extends ConsumerWidget {
  const StudentsEmpty({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Center(
        child: Appear(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppTheme.violet, AppTheme.blue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.violet.withValues(alpha: .45),
                      blurRadius: 40,
                      offset: const Offset(0, 16),
                    ),
                  ],
                ),
                child: const Icon(Icons.groups_rounded,
                    size: 56, color: Colors.white),
              ),
              const SizedBox(height: 28),
              const Text('No students yet',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('Add your class to start taking attendance',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => showStudentDialog(context, ref),
                icon: const Icon(Icons.add),
                label: const Text('Add student'),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () async {
                  await AppDb.seedDemo();
                  refreshData(ref);
                },
                child: const Text('Load demo students'),
              ),
            ]),
          ),
        ),
      );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.error_outline, size: 48),
          const SizedBox(height: 8),
          const Text('Something went wrong'),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
        ]),
      );
}