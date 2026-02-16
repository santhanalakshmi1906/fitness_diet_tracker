import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class WorkoutScreen extends StatefulWidget {
  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final nameCtrl = TextEditingController();
  final durationCtrl = TextEditingController();

  // 🔥 Calories burned per minute
  final Map<String, int> workoutCalories = {
    'walking': 5,
    'running': 10,
    'cycling': 8,
    'yoga': 4,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Workout Tracker")),
      body: Column(
        children: [
          buildTextField(nameCtrl, "Workout Name"),
          buildTextField(durationCtrl, "Duration (minutes)", number: true),

          ElevatedButton(
            onPressed: () async {
              String workout = nameCtrl.text.toLowerCase();
              int duration = int.tryParse(durationCtrl.text) ?? 0;

              int calPerMin = workoutCalories[workout] ?? 6;
              int totalCalories = calPerMin * duration;

              await DatabaseHelper.instance.addWorkout({
                'name': nameCtrl.text,
                'duration': duration,
                'calories': totalCalories,
                'date': DateTime.now().toString(),
              });

              nameCtrl.clear();
              durationCtrl.clear();
              setState(() {});
            },
            child: const Text("Add Workout"),
          ),

          Expanded(
            child: FutureBuilder(
              future: DatabaseHelper.instance.getWorkouts(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final data = snapshot.data as List<Map<String, dynamic>>;

                return ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (_, i) => ListTile(
                    title: Text(data[i]['name']),
                    subtitle: Text(
                      "Duration: ${data[i]['duration']} min | Calories: ${data[i]['calories']}",
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTextField(TextEditingController c, String label,
      {bool number = false}) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: TextField(
        controller: c,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
