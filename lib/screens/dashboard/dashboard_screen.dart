import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../profile/notifications_screen.dart';
import '../profile/user_profile_screen.dart';
// --- IMPORTS FOR QUICK ACTION PAGES ---
import '../quick_actions/workout_plan_screen.dart';
import '../quick_actions/diet_plan_screen.dart';
import '../quick_actions/fitness_tips_screen.dart';
import '../quick_actions/progress_tracking/progress_tracking_screen.dart';
import '../quick_actions/todo_list_screen.dart';

// Data model for a to-do item
class TodoItem {
  final String title;
  bool isDone;

  TodoItem({required this.title, this.isDone = false});
}

class DashboardScreen extends StatefulWidget {
  final VoidCallback navigateToChat;
  const DashboardScreen({super.key, required this.navigateToChat});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Timer _timer;
  String _currentQuote = "";
  final List<TodoItem> _tasks = [
    TodoItem(title: "Drink 2L of water", isDone: true),
    TodoItem(title: "Complete morning workout"),
    TodoItem(title: "Meal prep for tomorrow"),
    TodoItem(title: "Go for a 20-minute walk"),
  ];
  final TextEditingController _taskController = TextEditingController();
  final List<String> _fitnessQuotes = [
    "The only bad workout is the one that didn’t happen.",
    "Your body can stand almost anything. It’s your mind that you have to convince.",
    "Success isn’t always about greatness. It’s about consistency. Consistent hard work gains success.",
    "Train insane or remain the same.",
    "The pain you feel today will be the strength you feel tomorrow."
  ];

  @override
  void initState() {
    super.initState();
    _updateQuote();
    _timer = Timer.periodic(const Duration(minutes: 1), (Timer t) => _updateQuote());
  }

  @override
  void dispose() {
    _timer.cancel();
    _taskController.dispose();
    super.dispose();
  }

  void _updateQuote() {
    setState(() {
      _currentQuote = _fitnessQuotes[Random().nextInt(_fitnessQuotes.length)];
    });
  }

  void _addTask() {
    final title = _taskController.text.trim();
    if (title.isNotEmpty) {
      setState(() {
        _tasks.add(TodoItem(title: title));
        _taskController.clear();
      });
      FocusScope.of(context).unfocus();
    }
  }

  void _toggleTask(int index) {
    setState(() {
      _tasks[index].isDone = !_tasks[index].isDone;
    });
  }

  void _deleteTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/logo.png',
              height: 40,
              width: 40,
            ),
            const SizedBox(width: 12),
            const Text("LynxFit", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, size: 28),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsScreen()));
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0, left: 8.0),
            child: GestureDetector(
              onTap: () {
                 Navigator.push(context, MaterialPageRoute(builder: (context) => const UserProfileScreen()));
              },
              child: const CircleAvatar(
                backgroundColor: Colors.orange,
                child: Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSearchBar(),
            const SizedBox(height: 24),
            // --- UI CHANGE: Quote is now at the top ---
            _buildQuoteCard(),
            const SizedBox(height: 24),
            _buildAiCard(),
            const SizedBox(height: 24),
            _buildSectionHeader("Today's Tasks"),
            const SizedBox(height: 16),
            _buildTodoList(),
            const SizedBox(height: 24),
            _buildSectionHeader("Quick Actions"),
            const SizedBox(height: 16),
            _buildQuickActions(),
            const SizedBox(height: 24),
            _buildSectionHeader("Today's Summary"),
            const SizedBox(height: 16),
            _buildSummaryList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      decoration: InputDecoration(
        hintText: "Search for workouts, diets, or tips...",
        prefixIcon: const Icon(Icons.search, color: Colors.grey),
        suffixIcon: const Icon(Icons.mic, color: Colors.grey),
      ),
    );
  }

  Widget _buildQuoteCard() {
    return Center(
      child: Card(
        color: Colors.grey[900],
        elevation: 3,
        shadowColor: Colors.black.withOpacity(0.3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Text(
            '"$_currentQuote"',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              color: Colors.white,
              fontStyle: FontStyle.italic,
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildAiCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF2C1E10), const Color(0xFF3C2812)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
               CircleAvatar(
                 backgroundColor: Colors.orange[100],
                 radius: 24,
                 child: Image.asset(
                   'assets/logo.png',
                   height: 32,
                   width: 32,
                 ),
               ),
              const SizedBox(width: 12),
              const Text("LynxFit AI", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            "Hey there, superstar! ✨ Remember, every step counts on your journey. I'm here to cheer you on! Keep pushing! 💪",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.white70, height: 1.5),
          ),
          const SizedBox(height: 20),
          // --- UI CHANGE: Button is now full width ---
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.navigateToChat,
              child: const Text("Ask me anything!"),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSectionHeader(String title) {
    return Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white));
  }

  Widget _buildTodoList() {
    return Card(
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Add new task input
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taskController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Add a new task...",
                      hintStyle: TextStyle(color: Colors.grey[600]),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[700]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[700]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.orange),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onSubmitted: (_) => _addTask(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addTask,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.all(12),
                  ),
                  child: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Tasks list
            if (_tasks.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text(
                    "No tasks yet. Add one above!",
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ),
              )
            else
              ..._tasks.asMap().entries.map((entry) {
                final index = entry.key;
                final task = entry.value;
                return _buildTaskItem(task, index);
              }),
            // View all tasks button
            if (_tasks.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const TodoListScreen()),
                      );
                    },
                    child: const Text(
                      "View All Tasks",
                      style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskItem(TodoItem task, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Checkbox(
            value: task.isDone,
            onChanged: (_) => _toggleTask(index),
            activeColor: Colors.orange,
            checkColor: Colors.black,
          ),
          Expanded(
            child: Text(
              task.title,
              style: TextStyle(
                color: task.isDone ? Colors.grey[500] : Colors.white,
                fontSize: 16,
                decoration: task.isDone ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          IconButton(
            onPressed: () => _deleteTask(index),
            icon: const Icon(Icons.delete, color: Colors.red, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
  
  // --- UI CHANGE: New button style and responsive layout ---
  Widget _buildQuickActions() {
    final actions = [
      {'icon': Icons.fitness_center, 'label': 'Workout Plan', 'screen': const WorkoutPlanScreen()},
      {'icon': Icons.restaurant_menu, 'label': 'Diet Plan', 'screen': const DietPlanScreen()},
      {'icon': Icons.track_changes, 'label': 'Progress', 'screen': const ProgressTrackingScreen()},
      {'icon': Icons.lightbulb_outline, 'label': 'Tips', 'screen': const FitnessTipsScreen()},
    ];

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4, // 4 items per row
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: actions.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final action = actions[index];
        return _buildActionButton(
          action['icon'] as IconData,
          action['label'] as String,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => action['screen'] as Widget)),
        );
      },
    );
  }
  
  // --- UI CHANGE: New button widget with icon over text ---
  Widget _buildActionButton(IconData icon, String label, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[800]!),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.orange, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryList() {
    final summaryData = [
      {'icon': Icons.directions_walk, 'value': '7500', 'label': 'Steps', 'progress': 0.75},
      {'icon': Icons.local_fire_department, 'value': '1800', 'label': 'Calories', 'progress': 0.9},
      {'icon': Icons.bed, 'value': '7h 30m', 'label': 'Sleep', 'progress': 0.93},
      {'icon': Icons.opacity, 'value': '2.1L', 'label': 'Water', 'progress': 0.8},
      {'icon': Icons.monitor_heart, 'value': '120bpm', 'label': 'Heart Rate', 'progress': 0.6},
      {'icon': Icons.timer, 'value': '45min', 'label': 'Workout', 'progress': 0.75},
    ];

    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: summaryData.length,
        itemBuilder: (context, index) {
          final item = summaryData[index];
          return _buildSummaryCard(item['icon'] as IconData, item['value'] as String, item['label'] as String, item['progress'] as double);
        },
      ),
    );
  }
  
  Widget _buildSummaryCard(IconData icon, String value, String label, double progress) {
    return Card(
      color: Colors.grey[900],
      elevation: 3,
      shadowColor: Colors.black.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.orange, size: 28),
            const Spacer(),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(label, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[800],
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
            ),
          ],
        ),
      ),
    );
  }
}

