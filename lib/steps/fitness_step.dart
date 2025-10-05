import 'package:flutter/material.dart';

class FitnessStep extends StatefulWidget {
  final Function(Map<String, dynamic>) onDataChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const FitnessStep({super.key, required this.onDataChanged, required this.onNext, required this.onBack});

  @override
  _FitnessStepState createState() => _FitnessStepState();
}

class _FitnessStepState extends State<FitnessStep> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedLevel;
  // Use Lists to store multiple selections
  final List<String> _selectedGoals = [];
  String? _selectedConsistency;
  final List<String> _selectedWorkoutTypes = [];

  void _onNextPressed() {
    if (_formKey.currentState!.validate()) {
      final data = {
        'fitnessLevel': _selectedLevel,
        'goals': _selectedGoals, // Save the list
        'consistency': _selectedConsistency,
        'workoutTypes': _selectedWorkoutTypes, // Save the list
      };
      widget.onDataChanged(data);
      widget.onNext();
    } else {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please answer all questions to proceed.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  // Helper function to handle adding/removing from a list
  void _handleMultiSelection(List<String> selectionList, String value) {
    setState(() {
      if (selectionList.contains(value)) {
        selectionList.remove(value);
      } else {
        selectionList.add(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: _buildCard(
                title: "Fitness & Goals",
                subtitle: "Tell us about your fitness journey and aspirations.",
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildQuestion(
                      title: "1. Fitness Level",
                      options: ["Beginner", "Intermediate", "Advanced"],
                      selectedValue: _selectedLevel,
                      onSelected: (value) => setState(() => _selectedLevel = value),
                    ),
                    _buildMultiSelectQuestion(
                      title: "2. What's your main goal? (Select multiple)",
                      options: [
                        "Weight loss", "Weight gain", "Build muscle", "Improve flexibility",
                        "Boost endurance/cardio", "General fitness & wellbeing"
                      ],
                      selectedValues: _selectedGoals,
                      onSelected: (value) => _handleMultiSelection(_selectedGoals, value),
                    ),
                    _buildQuestion(
                      title: "3. How long can you be consistent?",
                      options: [
                        "Less than 1 month", "1–3 months", "3–6 months",
                        "6–12 months", "More than 1 year"
                      ],
                      selectedValue: _selectedConsistency,
                      onSelected: (value) => setState(() => _selectedConsistency = value),
                    ),
                    _buildMultiSelectQuestion(
                      title: "4. What type of workouts do you prefer? (Select multiple)",
                      options: [
                        "Gym workouts", "Home workouts (minimal equipment)", "Outdoor activities (running, etc.)",
                        "Yoga or Pilates", "Sports-based training", "A mix of everything"
                      ],
                      selectedValues: _selectedWorkoutTypes,
                      onSelected: (value) => _handleMultiSelection(_selectedWorkoutTypes, value),
                      isLast: true,
                    ),
                    // Hidden validator
                     FormField<String>(
                        builder: (state) => const SizedBox.shrink(),
                        validator: (value) {
                          if (_selectedLevel == null || _selectedGoals.isEmpty || _selectedConsistency == null || _selectedWorkoutTypes.isEmpty) {
                            return 'Please provide an answer for all questions.';
                          }
                          return null;
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Consistent button layout
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onBack,
                  child: const Text('Back'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _onNextPressed,
                  child: const Text('Next'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  // --- Reusable Widgets with improved styling ---
  Widget _buildCard({required String title, required String subtitle, required Widget child}) {
    return Card(
      color: const Color(0xFF1F1F1F),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            Text(subtitle, style: TextStyle(color: Colors.grey[400], fontSize: 14)),
            const SizedBox(height: 28),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildQuestion({ required String title, required List<String> options, required String? selectedValue, required ValueChanged<String> onSelected, bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8.0, runSpacing: 8.0,
            children: options.map((option) => _buildChip(
              label: option,
              isSelected: selectedValue == option,
              onSelected: (_) => onSelected(option),
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMultiSelectQuestion({ required String title, required List<String> options, required List<String> selectedValues, required ValueChanged<String> onSelected, bool isLast = false}) {
     return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8.0, runSpacing: 8.0,
            children: options.map((option) => _buildChip(
              label: option,
              isSelected: selectedValues.contains(option),
              onSelected: (_) => onSelected(option),
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildChip({required String label, required bool isSelected, required Function(bool) onSelected}) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: onSelected,
      backgroundColor: const Color(0xFF333333),
      selectedColor: Theme.of(context).primaryColor,
      labelStyle: TextStyle(color: isSelected ? Colors.black : Colors.white, fontWeight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: isSelected ? Theme.of(context).primaryColor : const Color(0xFF444444)),
      ),
    );
  }
}