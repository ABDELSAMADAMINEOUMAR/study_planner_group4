import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'database_helper.dart' as dbHelper;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://tcvsqypucaufvcfftwyc.supabase.co',
    anonKey: 'sb_publishable_EdNwPoBy3_kVhj8N4cWJCg_88Lz6P71',
  );
  runApp(const MyApp());
}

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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> goals = [];

  @override
  void initState() {
    super.initState();
    loadGoals();
  }

  Future<void> loadGoals() async {
    List<Map<String, dynamic>> saved = await dbHelper.getGoals();
    setState(() {
      goals = saved;
    });
  }

  int get totalHours {
    return goals.fold(0, (sum, goal) => sum + (goal['hours'] as int));
  }

  int get completedCount {
    return goals.where((goal) => goal['done'] == true).length;
  }

  int get remainingCount {
    return goals.where((goal) => goal['done'] == false).length;
  }

  Future<void> toggleDone(int index) async {
    bool newValue = !goals[index]['done'];
    await dbHelper.updateGoal(goals[index]['id'], newValue);
    setState(() {
      goals[index]['done'] = newValue;
    });
  }

  Future<void> deleteGoal(int index) async {
    await dbHelper.deleteGoal(goals[index]['id']);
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

    newGoal['id'] = await dbHelper.insertGoal(newGoal);

    setState(() {
      goals.add(newGoal);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Study Planner')),

      body: Column(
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
                      // LOGIC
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

      floatingActionButton: FloatingActionButton(
        onPressed: openAddGoal,
        child: const Icon(Icons.add),
      ),
    );
  }
}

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
      appBar: AppBar(title: const Text('Add Goal')),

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