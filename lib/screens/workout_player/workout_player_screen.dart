import 'dart:async';
import 'package:flutter/material.dart';
import '../quick_actions/workout_plan_screen.dart'; // To access the Exercise class
import 'workout_summary_screen.dart';

class WorkoutPlayerScreen extends StatefulWidget {
  final List<Exercise> exercises;

  const WorkoutPlayerScreen({super.key, required this.exercises});

  @override
  _WorkoutPlayerScreenState createState() => _WorkoutPlayerScreenState();
}

class _WorkoutPlayerScreenState extends State<WorkoutPlayerScreen> with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _timerController;

  int _currentExerciseIndex = 0;
  int _currentSet = 1;
  bool _isResting = false;
  final int _restTimeInSeconds = 60;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _timerController = AnimationController(
      vsync: this,
      duration: Duration(seconds: _restTimeInSeconds),
    )..addStatusListener((status) {
      if (status == AnimationStatus.dismissed) {
        setState(() {
          _isResting = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _timerController.dispose();
    super.dispose();
  }

  void _nextExercise() {
    if (_currentExerciseIndex < widget.exercises.length - 1) {
      setState(() {
        _currentExerciseIndex++;
        _currentSet = 1;
      });
      _pageController.animateToPage(
        _currentExerciseIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
    } else {
      _finishWorkout();
    }
  }
  
  void _completeSet() {
    final currentExercise = widget.exercises[_currentExerciseIndex];
    // A simple way to get the total number of sets from a string like "4 sets x 8-10 reps"
    final totalSets = int.tryParse(currentExercise.setsReps.split(' ')[0]) ?? 1;

    if (_currentSet < totalSets) {
      setState(() {
        _currentSet++;
        _isResting = true;
      });
      _timerController.reverse(from: 1.0);
    } else {
      _nextExercise();
    }
  }

  void _finishWorkout() {
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => const WorkoutSummaryScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.exercises.isEmpty) {
      return const Scaffold(body: Center(child: Text("No exercises in this plan.")));
    }
    
    final Exercise currentExercise = widget.exercises[_currentExerciseIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: _isResting
            ? _buildRestView()
            : _buildWorkoutView(currentExercise),
      ),
    );
  }

  Widget _buildWorkoutView(Exercise exercise) {
     final totalSets = int.tryParse(exercise.setsReps.split(' ')[0]) ?? 1;
    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Exercise ${_currentExerciseIndex + 1} of ${widget.exercises.length}", style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
              IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close)),
            ],
          ),
        ),
        
        // Exercise Image/Animation Placeholder
        Container(
          height: 250,
          margin: const EdgeInsets.symmetric(horizontal: 16.0),
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(20),
            image: const DecorationImage(
              image: NetworkImage('https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=2070&auto=format&fit=crop'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Exercise Details
        Text(exercise.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text("Set $_currentSet of $totalSets | ${exercise.setsReps.split('x').last.trim()}", style: TextStyle(color: Colors.grey[400], fontSize: 18)),
        const Spacer(),

        // Action Buttons
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
               SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _completeSet,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 20)),
                  child: const Text("Mark Set as Complete"),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(onPressed: _nextExercise, child: const Text("Skip Exercise", style: TextStyle(color: Colors.grey))),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildRestView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("REST", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 24),
        SizedBox(
          width: 200,
          height: 200,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: 1.0,
                strokeWidth: 10,
                backgroundColor: Colors.grey[800],
              ),
              AnimatedBuilder(
                animation: _timerController,
                builder: (context, child) {
                  return CircularProgressIndicator(
                    value: _timerController.value,
                    strokeWidth: 10,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
                  );
                },
              ),
              Center(
                child: AnimatedBuilder(
                  animation: _timerController,
                  builder: (context, child) {
                    final remainingTime = (_timerController.duration! * _timerController.value).inSeconds;
                    return Text(
                      "${remainingTime}s",
                      style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        TextButton(
          onPressed: () {
            _timerController.stop();
            setState(() => _isResting = false);
          },
          child: const Text("Skip Rest", style: TextStyle(color: Colors.orange, fontSize: 16)),
        )
      ],
    );
  }
}
