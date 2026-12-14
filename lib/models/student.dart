class Student {
  final int id, present, absent;
  final String name, roll, section;

  const Student({
    required this.id,
    required this.name,
    required this.roll,
    required this.section,
    required this.present,
    required this.absent,
  });

  factory Student.fromMap(Map<String, Object?> m) => Student(
        id: m['id'] as int,
        name: m['name'] as String,
        roll: m['roll'] as String,
        section: (m['section'] as String?) ?? '',
        present: m['p'] as int,
        absent: m['ab'] as int,
      );

  int get total => present + absent;
  double get percent => total == 0 ? 0 : present * 100 / total;

  /// Consecutive classes to attend to reach [min]%.
  int needToAttend(int min) {
    if (total == 0 || present * 100 >= min * total || min >= 100) return 0;
    return ((min * total - 100 * present) / (100 - min)).ceil();
  }

  /// Extra classes that can be missed while staying at or above [min]%.
  int canMiss(int min) {
    if (total == 0) return 0;
    final x = (present * 100 / min - total).floor();
    return x < 0 ? 0 : x;
  }
}