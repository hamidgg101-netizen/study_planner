import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_helper.dart';

final database = GoalsDatabase();
final firebase = FirebaseHelper();

// LOGIC: Anonymous authentication
Future<void> signInAnonymously() async {
  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }
  print('Firebase Login Successful');
  print('UID: ${FirebaseAuth.instance.currentUser?.uid}');
  print('Project: ${Firebase.app().options.projectId}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // LOGIC: Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // LOGIC: Authenticate user
  await signInAnonymously();

  // LOGIC: Initialize SQLite
  await database.initDatabase();
  runApp(const StudyPlanner());
}

class StudyPlanner extends StatefulWidget {
  const StudyPlanner({super.key});

  @override
  State<StudyPlanner> createState() => _StudyPlannerState();
}

class _StudyPlannerState extends State<StudyPlanner> {
  // LOGIC: Study plans data
  List<Map<String, dynamic>> plans = [];

  // LOGIC: Initialize state
  @override
  void initState() {
    super.initState();
    loadGoals();
  }

  // LOGIC: Load saved study goals
  Future<void> loadGoals() async {
    final data = await database.getGoals();

    if (!mounted) {
      return;
    }

    setState(() {
      plans = data;
    });
  }

  // LOGIC: Add study plan
  Future<void> addNewPlan(BuildContext context) async {
final result = await Navigator.push<Map<String, dynamic>>(
  context,
  PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 250),

    pageBuilder: (context, animation, secondaryAnimation) {
      return const AddGoalScreen();
    },

    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          ),
        ),
        child: child,
      );
    },
  ),
);

    if (result != null && mounted) {
      final id = await database.insertGoal(result);
      result['id'] = id;

      if (!mounted) {
        return;
      }

      setState(() {
        plans.add(result);
      });
      // NEW: Save goal to Firebase
      try {
        await firebase.insertGoal(result);
      } catch (e) {
        print('Firebase Error: $e');
      }
    }
  }

  // LOGIC: Change study plan status
  Future<void> changePlanStatus(int index) async {
    int id = plans[index]['id'];
    bool newStatus = !plans[index]['done'];
    await database.updateGoal(id, newStatus);

    if (!mounted) {
      return;
    }

    setState(() {
      for (var plan in plans) {
        if (plan['id'] == id) {
          plan['done'] = newStatus;
          break;
        }
      }
    });
    // LOGIC: Update Firebase
    try {
      await firebase.updateGoal(id, newStatus);
    } catch (e) {
      print('Firebase Update Error: $e');
    }
  }

  // LOGIC: Delete study plan
  Future<void> deletePlan(int index) async {
    int id = plans[index]['id'];
    await database.deleteGoal(id);

    if (!mounted) {
      return;
    }

    setState(() {
      plans.removeWhere((plan) {
        return plan['id'] == id;
      });
    });
    // LOGIC: Delete from Firebase
    try {
      await firebase.deleteGoal(id);
    } catch (e) {
      print('Firebase Delete Error: $e');
    }
  }

  // LOGIC: Calculate total study hours
  int get totalHours {
    return plans.fold<int>(0, (sum, plan) {
      return sum + (plan['hours'] as int);
    });
  }

  // LOGIC: Count completed plans
  int get completedGoals {
    return plans.where((plan) {
      return plan['done'] == true;
    }).length;
  }

  // LOGIC: Count remaining plans
  int get remainingGoals {
    return plans.where((plan) {
      return plan['done'] == false;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    // STATIC: Main application
    return MaterialApp(
      title: 'Study Planner',
      debugShowCheckedModeBanner: false,
      // STATIC: Main screen
      home: Scaffold(
        backgroundColor: const Color.fromARGB(255, 56, 87, 173),
        // STATIC: Application bar
        appBar: AppBar(
          title: Text('My Study Planner'),
          centerTitle: true,
          backgroundColor: const Color.fromARGB(255, 46, 83, 110),
          foregroundColor: Colors.white,
        ),

        // STATIC: Main screen content
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // STATIC: Screen heading
              const Text(
                'Study Plans',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 174, 195, 195),
                ),
              ),
              const SizedBox(height: 10),

              // CONNECTION: Display statistics
              Row(
                children: [
                  Expanded(
                    child: StatisticsCard(
                      title: 'Total Hours',
                      value: totalHours,
                    ),
                  ),
                  Expanded(
                    child: StatisticsCard(
                      title: 'Completed Goals',
                      value: completedGoals,
                    ),
                  ),
                  Expanded(
                    child: StatisticsCard(
                      title: 'Remaining Goals',
                      value: remainingGoals,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // CONNECTION: Display study plans
              Expanded(
                // Empty State Message
                child: plans.isEmpty
                    ? const Center(child: Text('No Study Plan Available',
                    style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
          ),))
                    : ListView.builder(
                        itemCount: plans.length,
                        itemBuilder: (context, index) {
                          return Card(
                            elevation: 3,

                            // ListTile
                            child: ListTile(
                              leading: Checkbox(
                                value: plans[index]['done'],
                                activeColor: const Color.fromARGB(
                                  255,
                                  44,
                                  53,
                                  44,
                                ),
                                checkColor: const Color.fromARGB(
                                  255,
                                  255,
                                  255,
                                  255,
                                ),
                                onChanged: (value) {
                                  changePlanStatus(index);
                                },
                              ),

                              title: Text(
                                plans[index]['subject'],

                                style: TextStyle(
                                  decoration: plans[index]['done']
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),

                              subtitle: Text('${plans[index]['hours']} Hours'),

                              trailing: IconButton(
                                icon: const Icon(Icons.delete),
                                color: const Color.fromARGB(255, 48, 44, 44),
                                onPressed: () {
                                  deletePlan(index);
                                },
                              ),
                              tileColor: const Color.fromARGB(
                                255,
                                105,
                                119,
                                129,
                              ),
                              textColor: const Color.fromARGB(255, 51, 48, 48),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),

        // CONNECTION: Add button
        floatingActionButton: Builder(
          builder: (context) {
            return FloatingActionButton(
              onPressed: () {
                addNewPlan(context);
              },
              backgroundColor: const Color.fromARGB(255, 46, 83, 110),
              foregroundColor: Colors.white,
              child: const Icon(Icons.add_card),
            );
          },
        ),
      ),
    );
  }
}

// STATIC: Reusable statistics card
class StatisticsCard extends StatelessWidget {
  final String title;
  final int value;
  const StatisticsCard({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color.fromARGB(255, 46, 83, 110),
      elevation: 4,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

      child: SizedBox(
        height: 100,

        child: Padding(
          padding: const EdgeInsets.all(8),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Expanded(
                child: Center(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ),

              Text(
                value.toString(),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// STATIC: Add goal screen
class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() {
    return _AddGoalScreen();
  }
}

class _AddGoalScreen extends State<AddGoalScreen> {
  // LOGIC: Input controllers
  final subjectController = TextEditingController();
  final hoursController = TextEditingController();

  // LOGIC: Validate and save study plan
  void validateData() {
    String subject = subjectController.text.trim();
    int? hours = int.tryParse(hoursController.text);

    if (subject.isEmpty || hours == null || hours <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid information'),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }
    // CONNECTION: Return valid study plan
    Navigator.pop(context, {'subject': subject, 'hours': hours, 'done': false});
  }

  // LOGIC: Release input controllers
  @override
  void dispose() {
    subjectController.dispose();
    hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 35, 112, 58),
      appBar: AppBar(
        title: const Text('Add Study Plan'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 46, 83, 110),
        foregroundColor: Colors.white,
      ),

      // STATIC: Input fields
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // STATIC: Subject heading
              const Text(
                'Subject Name',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              // STATIC: Subject field
              TextField(
                controller: subjectController,
                keyboardType: TextInputType.text,

                decoration: InputDecoration(
                  hintText: 'Enter subject name',
                  filled: true,
                  fillColor: const Color.fromARGB(255, 155, 172, 162),
                  prefixIcon: const Icon(Icons.book),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // STATIC: Hours heading
              const Text(
                'Study Hours',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              // STATIC: Hours field
              TextField(
                controller: hoursController,
                keyboardType: TextInputType.number,

                decoration: InputDecoration(
                  hintText: 'Enter study hours',
                  filled: true,
                  fillColor: const Color.fromARGB(255, 155, 172, 162),
                  prefixIcon: const Icon(Icons.access_time),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 35),

              // CONNECTION: Save button
              ElevatedButton(
                onPressed: () {
                  validateData();
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 46, 83, 110),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 55),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                child: const Text(
                  'Save',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
