import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseHelper {
  final db = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get goalsCollection {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return db.collection('users').doc(uid).collection('goals');
  }

  //Create Goal
  Future<void> insertGoal(Map<String, dynamic> goal) async {
    await goalsCollection.doc(goal['id'].toString()).set({
      'subject': goal['subject'],
      'hours': goal['hours'],
      'done': goal['done'],
    });
  }

  //Read Goals
  Future<List<Map<String, dynamic>>> getGoals() async {
    final snapshot = await goalsCollection.get();

    return snapshot.docs.map((doc) {
      final data = doc.data();

      return <String, dynamic>{
        'id': int.parse(doc.id),
        'subject': data['subject'],
        'hours': data['hours'],
        'done': data['done'],
      };
    }).toList();
  }

  // LOGIC: Update goal status
  Future<void> updateGoal(int id, bool done) async {
    await goalsCollection.doc(id.toString()).update({'done': done});
  }

  // LOGIC: Delete goal
  Future<void> deleteGoal(int id) async {
    await goalsCollection.doc(id.toString()).delete();
  }
}
