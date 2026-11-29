import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
// database
class GoalsDatabase {
  late Database db;

  Future<void> initDatabase() async {

    String path = join(
      await getDatabasesPath(),
      'goals.db',
    );

    db = await openDatabase(
      path,
      version: 1,

      onCreate: (db, version) async {
        await db.execute(
          '''
          CREATE TABLE goals (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            subject TEXT,
            hours INTEGER,
            done INTEGER
          )
          '''
        );
      },
    );
  }



// LOGIC: Insert study goal
  Future<int> insertGoal(Map<String, dynamic> goal) async {

  Map<String, dynamic> data = {
    'subject': goal['subject'],
    'hours': goal['hours'],
    'done': goal['done'] ? 1 : 0,
  };

  return await db.insert('goals', data);
}

  // LOGIC: Retrieve study goals
Future<List<Map<String, dynamic>>> getGoals() async {

  final rows = await db.query('goals');

  return rows.map((row) {
    return <String, dynamic>{
      'id': row['id'],
      'subject': row['subject'],
      'hours': row['hours'],
      'done': row['done'] == 1,
    };
  }).toList();
}

// LOGIC: Update goal status
Future<void> updateGoal(int id, bool done) async {
  await db.update(
    'goals',
    {'done': done ? 1 : 0},
    where: 'id = ?',
    whereArgs: [id],
  );
}

	// LOGIC: Delete study goal
Future<void> deleteGoal(int id) async {
  await db.delete(
    'goals',
    where: 'id = ?',
    whereArgs: [id],
  );
}
}