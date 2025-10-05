import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PersonalDetailsStep extends StatefulWidget {
  final Function(Map<String, dynamic>) onDataChanged;
  final VoidCallback onNext;

  const PersonalDetailsStep({super.key, required this.onDataChanged, required this.onNext});

  @override
  _PersonalDetailsStepState createState() => _PersonalDetailsStepState();
}

class _PersonalDetailsStepState extends State<PersonalDetailsStep> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _nicknameController = TextEditingController();
  final _dobController = TextEditingController();
  final _genderController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  int? _age;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // Allow user to set their full name, pre-fill if available
      _fullNameController.text = user.displayName ?? '';
      // Email is fetched and locked
      _emailController.text = user.email ?? '';
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _nicknameController.dispose();
    _dobController.dispose();
    _genderController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1920),
      // User must be at least 12 years old
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 12)),
      helpText: 'Select your date of birth',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.orange,
              onPrimary: Colors.black,
              surface: Color(0xFF121212),
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: const Color(0xFF212121),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
        // Calculate age
        _age = DateTime.now().year - picked.year;
        if (DateTime.now().month < picked.month ||
            (DateTime.now().month == picked.month && DateTime.now().day < picked.day)) {
          _age = _age! - 1;
        }
      });
    }
  }

  void _onNextPressed() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final data = {
        'fullName': _fullNameController.text.trim(),
        'nickname': _nicknameController.text.trim(),
        'dateOfBirth': _dobController.text,
        'age': _age,
        'gender': _genderController.text,
        'phoneNumber': _phoneController.text.trim(),
        'email': _emailController.text, // Email is already set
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
                title: "Personal Details",
                subtitle: "Provide the necessary information to personalize your experience.",
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTextField(label: "Full Name", controller: _fullNameController, hint: "Enter your full name"),
                    _buildTextField(label: "Nickname", controller: _nicknameController, hint: "Optional, e.g., 'JJ'", isOptional: true, helperText: "How would you like our AI to address you?"),
                    _buildTextField(
                      label: "Date of Birth",
                      controller: _dobController,
                      hint: "Select your date",
                      readOnly: true,
                      onTap: () => _selectDate(context),
                      suffixIcon: const Icon(Icons.calendar_today, color: Colors.grey),
                    ),
                    if (_age != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0, left: 4.0, bottom: 16.0),
                        child: Text("You are $_age years old.", style: TextStyle(color: Colors.grey[400])),
                      ),
                    _buildDropdownField(label: "Gender", controller: _genderController, hint: "Select Gender", items: ["Male", "Female", "Prefer not to say"]),
                    _buildTextField(label: "Phone Number", controller: _phoneController, hint: "e.g., +1234567890", keyboardType: TextInputType.phone, isOptional: true),
                    _buildTextField(label: "Email", controller: _emailController, hint: "your.email@example.com", readOnly: true),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Consistent button layout
          Row(
            children: [
              const Expanded(child: SizedBox.shrink()), // Placeholder for alignment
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

  Widget _buildTextField({required String label, required TextEditingController controller, required String hint, bool isOptional = false, String? helperText, bool readOnly = false, TextInputType? keyboardType, VoidCallback? onTap, Icon? suffixIcon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            readOnly: readOnly,
            onTap: onTap,
            keyboardType: keyboardType,
            style: TextStyle(color: readOnly ? Colors.grey[400] : Colors.white),
            decoration: InputDecoration(
              hintText: hint,
              suffixIcon: suffixIcon,
              fillColor: readOnly ? const Color(0xFF2A2A2A) : const Color(0xFF333333),
            ),
            validator: (value) {
              if (!isOptional && (value == null || value.trim().isEmpty)) {
                return 'This field cannot be empty';
              }
              return null;
            },
          ),
          if (helperText != null)
            Padding(
              padding: const EdgeInsets.only(top: 6.0, left: 4.0),
              child: Text(helperText, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
            ),
        ],
      ),
    );
  }

  Widget _buildDropdownField({required String label, required TextEditingController controller, required String hint, required List<String> items}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: controller.text.isEmpty ? null : controller.text,
            hint: Text(hint),
            items: items.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                controller.text = newValue!;
              });
            },
            validator: (value) => value == null || value.isEmpty ? 'Please select an option' : null,
          ),
        ],
      ),
    );
  }
}