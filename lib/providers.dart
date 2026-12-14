import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'data/db.dart';
import 'models/student.dart';

String dateKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

final statsProvider = FutureProvider<List<Student>>((ref) => AppDb.students());

final dayProvider = FutureProvider.family<Map<int, String>, String>(
    (ref, date) => AppDb.dayRecords(date));

final historyProvider =
    FutureProvider<List<Map<String, Object?>>>((ref) => AppDb.dateSummary());

/// Call after any database change so every screen refreshes.
void refreshData(WidgetRef ref) {
  ref.invalidate(statsProvider);
  ref.invalidate(historyProvider);
  ref.invalidate(dayProvider);
}

class MinNotifier extends Notifier<int> {
  @override
  int build() => 75;
}

class SearchNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String v) => state = v;
}

class FilterNotifier extends Notifier<String> {
  @override
  String build() => 'All';
  void set(String v) => state = v;
}

class DateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();
  void set(DateTime v) => state = v;
}

final minProvider = NotifierProvider<MinNotifier, int>(MinNotifier.new);
final searchProvider = NotifierProvider<SearchNotifier, String>(SearchNotifier.new);
final filterProvider = NotifierProvider<FilterNotifier, String>(FilterNotifier.new);
final dateProvider = NotifierProvider<DateNotifier, DateTime>(DateNotifier.new);