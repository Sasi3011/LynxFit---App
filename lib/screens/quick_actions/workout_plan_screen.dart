import 'package:flutter/material.dart';

// Data model for an exercise
class Exercise {
  final String name;
  final String setsReps;
  bool isCompleted;

  Exercise({required this.name, required this.setsReps, this.isCompleted = false});
}

// Dummy data for the weekly plan
final Map<String, List<Exercise>> weeklyPlan = {
  'Mon': [
    Exercise(name: 'Bench Press', setsReps: '4 sets x 8-10 reps'),
    Exercise(name: 'Incline Dumbbell Press', setsReps: '3 sets x 12 reps'),
    Exercise(name: 'Cable Flyes', setsReps: '3 sets x 15 reps'),
    Exercise(name: 'Tricep Pushdowns', setsReps: '4 sets x 12 reps'),
  ],
  'Tue': [
    Exercise(name: 'Squats', setsReps: '4 sets x 8-10 reps'),
    Exercise(name: 'Leg Press', setsReps: '3 sets x 12 reps'),
    Exercise(name: 'Leg Extensions', setsReps: '3 sets x 15 reps'),
    Exercise(name: 'Calf Raises', setsReps: '5 sets x 20 reps'),
  ],
  'Wed': [Exercise(name: 'Rest Day', setsReps: 'Focus on recovery & stretching')],
  'Thu': [
    Exercise(name: 'Pull Ups', setsReps: '4 sets x max reps'),
    Exercise(name: 'Barbell Rows', setsReps: '3 sets x 10 reps'),
    Exercise(name: 'Lat Pulldowns', setsReps: '3 sets x 12 reps'),
    Exercise(name: 'Bicep Curls', setsReps: '4 sets x 12 reps'),
  ],
  'Fri': [
    Exercise(name: 'Overhead Press', setsReps: '4 sets x 8-10 reps'),
    Exercise(name: 'Lateral Raises', setsReps: '3 sets x 15 reps'),
    Exercise(name: 'Face Pulls', setsReps: '3 sets x 15 reps'),
    Exercise(name: 'Shrugs', setsReps: '4 sets x 12 reps'),
  ],
  'Sat': [Exercise(name: 'Cardio & Abs', setsReps: '30 mins HIIT + core circuit')],
  'Sun': [Exercise(name: 'Active Recovery', setsReps: 'Light walk or yoga')],
};


class WorkoutPlanScreen extends StatefulWidget {
  const WorkoutPlanScreen({super.key});

  @override
  _WorkoutPlanScreenState createState() => _WorkoutPlanScreenState();
}

class _WorkoutPlanScreenState extends State<WorkoutPlanScreen> {
  String _selectedDay = 'Mon';
  final List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final exercises = weeklyPlan[_selectedDay]!;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Weekly Workout Schedule"),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildDaySelector(),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: exercises.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final exercise = exercises[index];
                return _buildExerciseTile(exercise);
              },
            ),
          ),
        ],
      ),
       floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        label: const Text("Start Workout"),
        icon: const Icon(Icons.play_arrow),
        backgroundColor: Colors.orange,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildDaySelector() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      color: Colors.black,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Row(
          children: _days.map((day) {
            final isSelected = _selectedDay == day;
            return GestureDetector(
              onTap: () => setState(() => _selectedDay = day),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4.0),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.orange : Colors.grey[900],
                  borderRadius: BorderRadius.circular(20.0),
                ),
                child: Text(
                  day,
                  style: TextStyle(
                    color: isSelected ? Colors.black : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildExerciseTile(Exercise exercise) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Row(
        children: [
          Icon(Icons.fitness_center, color: Colors.orange, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exercise.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(exercise.setsReps, style: TextStyle(color: Colors.grey[400], fontSize: 14)),
              ],
            ),
          ),
          Checkbox(
            value: exercise.isCompleted,
            onChanged: (bool? value) {
              setState(() {
                exercise.isCompleted = value!;
              });
            },
            activeColor: Colors.orange,
            checkColor: Colors.black,
            side: BorderSide(color: Colors.grey[700]!),
          ),
        ],
      ),
    );
  }
}

