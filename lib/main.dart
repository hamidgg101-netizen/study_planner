import 'package:flutter/material.dart';

void main(){
  runApp(const StudyPlanner());
}

class StudyPlanner extends StatelessWidget{
 const StudyPlanner({super.key});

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
          color: Color.fromARGB(255, 174, 195, 195)
        ),
      ),
      const SizedBox(height: 10),

// STATIC: First study plan
      Card(
  elevation: 3,
  child: ListTile(
    title: const Text('English 2'),
    subtitle: const Text('2 Hours'),
    trailing: const Icon(Icons.book),
    tileColor: const Color.fromARGB(255, 105, 119, 129),
    textColor: const Color.fromARGB(255, 51, 48, 48),
  ),
),


// STATIC: Second study plan
    Card(
  elevation: 3,
  child: ListTile(
    title: const Text('Advanced Programming'),
    subtitle: const Text('1 Hour'),
    trailing: const Icon(Icons.code),
    tileColor: const Color.fromARGB(255, 105, 119, 129),
    textColor: const Color.fromARGB(255, 51, 48, 48),
    
  ),
),

// STATIC: Third study plan
    Card(
  elevation: 3,
  child: ListTile(
    title: const Text('Financial Accounting'),
    subtitle: const Text('2 Hours'),
    trailing: const Icon(Icons.money_sharp),
    tileColor: const Color.fromARGB(255, 105, 119, 129),
    textColor: const Color.fromARGB(255, 51, 48, 48),
  ),
),

    ],
  ),
),

// STATIC: Add button
floatingActionButton: FloatingActionButton(
  onPressed: () {},
  backgroundColor: const Color.fromARGB(255, 46, 83, 110),
  foregroundColor: Colors.white,
  child: const Icon(Icons.add_card),
),

     ) );
  }
}