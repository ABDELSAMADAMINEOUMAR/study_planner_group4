import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// STATIC
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}

// STATIC
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // LOGIC
  // CONNECTION 1: will be loaded from the database in Phase 5
  List<Map<String, dynamic>> goals = [
    {'subject': 'Mathematics', 'hours': 10, 'done': false},
    {'subject': 'Physics', 'hours': 8, 'done': false},
    {'subject': 'Dart & Flutter', 'hours': 12, 'done': true},
  ];
  int get totalHours {
    return goals.fold(0, (sum, goal) => sum + (goal['hours'] as int));
  }
  int get completedCount {
    return goals.where((goal) => goal['done'] == true).length;
  }

  int get remainingCount {
    return goals.where((goal) => goal['done'] == false).length;
  }
  void toggleDone(int index) {
    setState(() {
      goals[index]['done'] = !goals[index]['done'];
    });
  }
  void deleteGoal(int index) {
    setState(() {
      goals.removeAt(index);
    });
  }
  Future<void> openAddGoal() async {
    Map<String, dynamic>? newGoal = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (context) => const AddGoalScreen()),
    );

    if (newGoal == null) {
      return;
    }

    setState(() {
      goals.add(newGoal);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC
      appBar: AppBar(title: const Text('My Study Planner'))       body: Column(
        children: [
          Row(
            children: [
              Expanded(child: StatCard(title: 'Total hours', value: '$totalHours')),
              Expanded(child: StatCard(title: 'Completed', value: '$completedCount')),
              Expanded(child: StatCard(title: 'Remaining', value: '$remainingCount')),
            ],
          ),
            const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'My Goals',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),

          Expanded(
            child: goals.isEmpty
                ? const Center(child: Text('No goals yet. Tap + to add one.'))
                : ListView.builder(
                    itemCount: goals.length,
                    itemBuilder: (context, index) {
                      Map<String, dynamic> goal = goals[index];
                      bool isDone = goal['done'];

                      return Card(
                        child: ListTile(
                          onTap: () => toggleDone(index),
                          leading: Checkbox(
                            value: isDone,
                            onChanged: (value) => toggleDone(index),
                          ),
                          title: Text(
                            goal['subject'],
                            style: TextStyle(
                              decoration: isDone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          subtitle: Text('${goal['hours']} hours'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => deleteGoal(index),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      // STATIC
      floatingActionButton: FloatingActionButton(
        onPressed: openAddGoal,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// STATIC: one card, used three times
class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(title),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

// STATIC: the second screen, where the user types a new goal
class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  final TextEditingController subjectController = TextEditingController();
  final TextEditingController hoursController = TextEditingController();

  String? subjectError;
  String? hoursError;

  @override
  void dispose() {
    subjectController.dispose();
    hoursController.dispose();
    super.dispose();
  }

  // LOGIC
  void saveGoal() {
    String subject = subjectController.text.trim();
    int? hours = int.tryParse(hoursController.text.trim());

    setState(() {
      subjectError = subject.isEmpty ? 'Please enter a subject' : null;
      hoursError = (hours == null || hours <= 0)
          ? 'Please enter a number greater than 0'
          : null;
    });

    if (subjectError != null || hoursError != null) {
      return;
    }

    Navigator.pop(context, {'subject': subject, 'hours': hours, 'done': false});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC
      appBar: AppBar(title: const Text('Add Goal')),

      // STATIC
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: subjectController,
              decoration: InputDecoration(
                labelText: 'Subject',
                errorText: subjectError,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: hoursController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Hours',
                errorText: hoursError,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: saveGoal,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}