import 'package:birthday_app/providers_Model/BirthdayModel.dart';
import 'package:birthday_app/providers_Model/databaseProvider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final databaseProvider = Provider<DatabaseHelper>((ref) {
  final helper = DatabaseHelper();

  ref.onDispose(() {
    helper.close();
  });
  return helper;
});

final birthdayListProvider =
    StateNotifierProvider<BirthdayListNotifier, List<Birthday>>(
      (ref) => BirthdayListNotifier(ref),
    );

class BirthdayListNotifier extends StateNotifier<List<Birthday>> {
  final Ref ref;
  BirthdayListNotifier(this.ref) : super([]) {
    loadBirthdays();
  }

  Future<void> loadBirthdays() async {
    final db = ref.read(databaseProvider);
    final rows = await db.getAllBirthday();
    state = rows.map((r) => Birthday.fromMap(r)).toList();
  }

  Future<void> addBirthday(Birthday birthday) async {
    final db = ref.read(databaseProvider);
    final newId = await db.insertBirthday(birthday.toMap());
    final inserted = birthday.copyWith(id: newId);
    state = [...state, inserted];
  }

  Future<void> updateBirthday(int id, Birthday updated) async {
    final db = ref.read(databaseProvider);
    await db.updateBirthday(id, updated.toMap());
    state = state
        .map((b) => b.id == id ? updated.copyWith(id: id) : b)
        .toList();
  }

  Future<void> deleteBirthday(int id) async {
    final db = ref.read(databaseProvider);
    await db.deleteBirthday(id);
    state = state.where((b) => b.id != id).toList();
  }

  List<Birthday> upcomingBirthdays({int daysAhead = 7}) {
    final now = DateTime.now();
    final withDaysUntil = state
        .map((b) {
          final dob = DateTime.fromMillisecondsSinceEpoch(b.birthdate);
          DateTime next = DateTime(now.year, dob.month, dob.day);

          if (!next.isAfter(now))
            next = DateTime(now.year + 1, dob.month, dob.day);

          final daysUntil = next.difference(now).inDays;
          return MapEntry(b, daysUntil);
        })
        .where((e) => e.value <= daysAhead)
        .toList();

    withDaysUntil.sort((a, b) => a.value.compareTo(b.value));
    return withDaysUntil.map((e) => e.key).toList();
  }
}
