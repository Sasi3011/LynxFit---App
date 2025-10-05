import 'package:flutter/material.dart';

class PhysicalStep extends StatefulWidget {
  final Function(Map<String, dynamic>) onDataChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const PhysicalStep({super.key, required this.onDataChanged, required this.onNext, required this.onBack});

  @override
  _PhysicalStepState createState() => _PhysicalStepState();
}

class _PhysicalStepState extends State<PhysicalStep> {
  final _formKey = GlobalKey<FormState>();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  double? _bmi;

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }
  
  void _calculateBmi() {
    final double? height = double.tryParse(_heightController.text);
    final double? weight = double.tryParse(_weightController.text);

    if (height != null && height > 0 && weight != null && weight > 0) {
      final double heightInMeters = height / 100;
      setState(() {
        _bmi = weight / (heightInMeters * heightInMeters);
      });
    } else {
      setState(() {
        _bmi = null;
      });
    }
  }

  void _onNextPressed() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final data = {
        'heightCm': double.tryParse(_heightController.text),
        'weightKg': double.tryParse(_weightController.text),
        'bmi': _bmi,
      };
      widget.onDataChanged(data);
      widget.onNext();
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
                title: "Physical Details",
                subtitle: "This helps us calculate metrics like your BMI.",
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTextField(
                      label: "Height (cm)",
                      controller: _heightController,
                      hint: "e.g., 175",
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _calculateBmi(),
                    ),
                    _buildTextField(
                      label: "Weight (kg)",
                      controller: _weightController,
                      hint: "e.g., 70",
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _calculateBmi(),
                    ),
                    if (_bmi != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
                        child: Center(
                          child: Column(
                            children: [
                              Text("Your approximate BMI is", style: TextStyle(color: Colors.grey[400], fontSize: 16)),
                              const SizedBox(height: 4),
                              Text(_bmi!.toStringAsFixed(1), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.orange)),
                            ],
                          ),
                        ),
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

  Widget _buildTextField({required String label, required TextEditingController controller, required String hint, TextInputType? keyboardType, Function(String)? onChanged}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: hint,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'This field cannot be empty';
              }
              if (double.tryParse(value) == null) {
                return 'Please enter a valid number';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}

