import 'package:flutter/material.dart';

class HealthStep extends StatefulWidget {
  final Function(Map<String, dynamic>) onDataChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const HealthStep({super.key, required this.onDataChanged, required this.onNext, required this.onBack});

  @override
  _HealthStepState createState() => _HealthStepState();
}

class _HealthStepState extends State<HealthStep> {
  final _formKey = GlobalKey<FormState>();

  String? _alcoholConsumption;
  String? _smokingHabit;
  String? _hasHealthIssues;
  String? _hasPastTreatments;
  String? _hasCurrentTreatments;

  final _healthIssuesController = TextEditingController();
  final _pastTreatmentsController = TextEditingController();
  final _currentTreatmentsController = TextEditingController();
  
  @override
  void dispose() {
    _healthIssuesController.dispose();
    _pastTreatmentsController.dispose();
    _currentTreatmentsController.dispose();
    super.dispose();
  }

  void _onFinishPressed() {
    if (_formKey.currentState!.validate()) {
      final data = {
        'alcoholConsumption': _alcoholConsumption,
        'smokingHabit': _smokingHabit,
        'healthIssues': _hasHealthIssues == 'Yes' ? _healthIssuesController.text.trim() : 'None',
        'pastTreatments': _hasPastTreatments == 'Yes' ? _pastTreatmentsController.text.trim() : 'None',
        'currentTreatments': _hasCurrentTreatments == 'Yes' ? _currentTreatmentsController.text.trim() : 'None',
      };
      widget.onDataChanged(data);
      widget.onNext(); // This will trigger the save profile function in the parent
    } else {
        ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please answer all questions to proceed.'),
          backgroundColor: Colors.red,
        ),
      );
    }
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
                title: "Health & Lifestyle Check",
                subtitle: "This information helps in creating a safe and effective plan.",
                child: Column(
                  children: [
                    _buildQuestion(
                      title: "1. Do you consume alcohol?",
                      options: ["Yes, regularly", "Occasionally", "Rarely", "None"],
                      selectedValue: _alcoholConsumption,
                      onSelected: (value) => setState(() => _alcoholConsumption = value),
                    ),
                    _buildQuestion(
                      title: "2. Do you smoke?",
                      options: ["Yes, regularly", "Occasionally", "Rarely", "None"],
                      selectedValue: _smokingHabit,
                      onSelected: (value) => setState(() => _smokingHabit = value),
                    ),
                    _buildConditionalTextField(
                      title: "3. Do you have any health issues?",
                      selectedValue: _hasHealthIssues,
                      onSelected: (value) => setState(() => _hasHealthIssues = value),
                      controller: _healthIssuesController,
                      hintText: "Please list your health issues (e.g., diabetes, hypertension, etc.)"
                    ),
                    _buildConditionalTextField(
                      title: "4. Have you had any past treatments?",
                      selectedValue: _hasPastTreatments,
                      onSelected: (value) => setState(() => _hasPastTreatments = value),
                      controller: _pastTreatmentsController,
                      hintText: "Please provide details (e.g., surgery, therapy, etc.)"
                    ),
                     _buildConditionalTextField(
                      title: "5. Are you undergoing any current treatments?",
                      selectedValue: _hasCurrentTreatments,
                      onSelected: (value) => setState(() => _hasCurrentTreatments = value),
                      controller: _currentTreatmentsController,
                      hintText: "Please provide details (e.g., medication, physiotherapy, etc.)",
                      isLast: true,
                    ),
                    // Hidden validator
                    FormField<String>(
                        builder: (state) => const SizedBox.shrink(),
                        validator: (value) {
                          if (_alcoholConsumption == null || _smokingHabit == null || _hasHealthIssues == null || _hasPastTreatments == null || _hasCurrentTreatments == null) {
                            return 'Please answer all questions.';
                          }
                          if (_hasHealthIssues == 'Yes' && _healthIssuesController.text.trim().isEmpty) return 'Please list your health issues.';
                          if (_hasPastTreatments == 'Yes' && _pastTreatmentsController.text.trim().isEmpty) return 'Please provide details of past treatments.';
                          if (_hasCurrentTreatments == 'Yes' && _currentTreatmentsController.text.trim().isEmpty) return 'Please provide details of current treatments.';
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
                  onPressed: _onFinishPressed,
                  child: const Text('Finish'),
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

  Widget _buildConditionalTextField({ required String title, required String? selectedValue, required ValueChanged<String> onSelected, required TextEditingController controller, required String hintText, bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildChip(label: "Yes", isSelected: selectedValue == "Yes", onSelected: (_) => onSelected("Yes")),
              const SizedBox(width: 8),
              _buildChip(label: "None", isSelected: selectedValue == "None", onSelected: (_) { onSelected("None"); controller.clear(); }),
            ],
          ),
          if (selectedValue == 'Yes')
            Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: TextFormField(
                controller: controller, maxLines: 3,
                decoration: InputDecoration(hintText: hintText, alignLabelWithHint: true),
              ),
            )
        ],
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

