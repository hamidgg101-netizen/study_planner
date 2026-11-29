import 'package:flutter/material.dart';
// phase:2
void main(){
  runApp(const StudyPlanner());
}

class StudyPlanner extends StatefulWidget{
 const StudyPlanner({super.key});

  @override
  State<StudyPlanner> createState() => _StudyPlannerState();
}

class _StudyPlannerState extends State<StudyPlanner> {

  // LOGIC: Study plans data
List<Map<String, dynamic>> plans = [
  {
    'subject': 'English 2',
    'hours': 2,
    'done': false,
  },
  {
    'subject': 'Advanced Programming',
    'hours': 1,
    'done': false,
  },

  {
    'subject': 'Financial Accounting',
    'hours': 2,
    'done': false,
  },
];

// LOGIC: Add study plan
void addNewPlan() {
  setState(() {
    plans.add({
    'subject': 'Distributed Systems',
    'hours': 1,
    'done': false,
    });
  });
}

// LOGIC: Change study plan status
void changePlanStatus(int index) {
  setState(() {
    plans[index]['done'] = ! plans[index]['done'];
  });
}


// LOGIC: Delete study plan
void deletePlan(int index) {
  setState(() {
    plans.removeAt(index);
  });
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
          color: Color.fromARGB(255, 174, 195, 195)
        ),
      ),
      const SizedBox(height: 10),

 // CONNECTION: Display study plans
 Expanded(
  child: ListView.builder(
    itemCount: plans.length,
    itemBuilder: (context, index) {
      return Card(
        elevation: 3,


// ListTile
        child: ListTile(

leading:Checkbox(
  value: plans[index]['done'],
   activeColor: const Color.fromARGB(255, 44, 53, 44),
  checkColor: const Color.fromARGB(255, 255, 255, 255),
  onChanged: (value) {
    changePlanStatus(index);
  },
),

          title: Text(plans[index]['subject'],
          
       style: TextStyle(
       decoration: plans[index]['done']? TextDecoration.lineThrough: TextDecoration.none,
          ),
          ),

          subtitle:Text('${plans[index]['hours']} Hours'),

          trailing:IconButton(
  icon: const Icon(Icons.delete),
  color: const Color.fromARGB(255, 48, 44, 44),
  onPressed: () {
    deletePlan(index);
  },
),
          tileColor: const Color.fromARGB(255, 105, 119, 129),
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
floatingActionButton: FloatingActionButton(
  onPressed: () {
      addNewPlan();
  },
  backgroundColor: const Color.fromARGB(255, 46, 83, 110),
  foregroundColor: Colors.white,
  child: const Icon(Icons.add_card),
),

     ) );
  }
}