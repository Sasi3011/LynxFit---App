import 'package:flutter/material.dart';

// Data model for a to-do item
class TodoItem {
  final String title;
  bool isDone;

  TodoItem({required this.title, this.isDone = false});
}

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  _TodoListScreenState createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final List<TodoItem> _tasks = [
    TodoItem(title: "Drink 2L of water", isDone: true),
    TodoItem(title: "Complete morning workout"),
    TodoItem(title: "Meal prep for tomorrow"),
    TodoItem(title: "Go for a 20-minute walk"),
  ];
  final TextEditingController _taskController = TextEditingController();

  void _addTask() {
    final title = _taskController.text.trim();
    if (title.isNotEmpty) {
      setState(() {
        _tasks.add(TodoItem(title: title));
        _taskController.clear();
      });
      // Hide the keyboard
      FocusScope.of(context).unfocus();
    }
  }

  void _deleteTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily To-Do List"),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                return _buildTaskTile(task, index);
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildTaskTile(TodoItem task, int index) {
    return Dismissible(
      key: Key(task.title + index.toString()),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _deleteTask(index),
      background: Container(
        padding: const EdgeInsets.only(right: 20.0),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red[900],
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: const Icon(Icons.delete_sweep, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12.0),
        color: Colors.grey[900],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          title: Text(
            task.title,
            style: TextStyle(
              color: task.isDone ? Colors.grey : Colors.white,
              decoration: task.isDone ? TextDecoration.lineThrough : TextDecoration.none,
            ),
          ),
          trailing: Checkbox(
            value: task.isDone,
            onChanged: (bool? value) {
              setState(() {
                task.isDone = value!;
              });
            },
            activeColor: Colors.orange,
            checkColor: Colors.black,
            side: BorderSide(color: Colors.grey[700]!),
          ),
        ),
      ),
    );
  }
  
  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(top: BorderSide(color: Colors.grey[900]!)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _taskController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Add a new task...",
                  fillColor: Colors.grey[900],
                ),
                onSubmitted: (_) => _addTask(),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: _addTask,
              style: ElevatedButton.styleFrom(
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(16),
              ),
              child: const Icon(Icons.add),
            )
          ],
        ),
      ),
    );
  }
}
