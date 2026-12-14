import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/db.dart';
import '../models/student.dart';
import '../providers.dart';

Future<void> showStudentDialog(BuildContext context, WidgetRef ref,
    {Student? student}) {
  final name = TextEditingController(text: student?.name);
  final roll = TextEditingController(text: student?.roll);
  final section = TextEditingController(text: student?.section);
  final form = GlobalKey<FormState>();
  String? rollError;

  String? required(String? v, String msg) =>
      (v == null || v.trim().isEmpty) ? msg : null;

  return showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(student == null ? 'Add student' : 'Edit student'),
        content: SingleChildScrollView(
          child: Form(
            key: form,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextFormField(
                controller: name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Student name'),
                validator: (v) => required(v, 'Enter the student name'),
              ),
              TextFormField(
                controller: roll,
                decoration: InputDecoration(
                    labelText: 'Roll number / USN', errorText: rollError),
                onChanged: (_) {
                  if (rollError != null) setState(() => rollError = null);
                },
                validator: (v) => required(v, 'Enter the roll number'),
              ),
              TextFormField(
                controller: section,
                decoration: const InputDecoration(labelText: 'Class / section'),
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (!form.currentState!.validate()) return;
              try {
                await AppDb.saveStudent(
                    name.text.trim(), roll.text.trim(), section.text.trim(),
                    id: student?.id);
                refreshData(ref);
                if (ctx.mounted) Navigator.pop(ctx);
              } catch (_) {
                setState(() => rollError = 'This roll number already exists');
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}