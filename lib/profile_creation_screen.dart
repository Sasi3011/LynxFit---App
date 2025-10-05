import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// Import the step pages
import 'steps/personal_details_step.dart';
import 'steps/physical_step.dart';
import 'steps/fitness_step.dart';
import 'steps/health_step.dart';

class ProfileCreationScreen extends StatefulWidget {
  const ProfileCreationScreen({super.key});

  @override
  _ProfileCreationScreenState createState() => _ProfileCreationScreenState();
}

class _ProfileCreationScreenState extends State<ProfileCreationScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final int _totalSteps = 4;

  // This map will hold all the data from all steps
  final Map<String, dynamic> _formData = {};

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
  }

  void _nextPage() {
    if (_currentPage < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    } else {
      // Last step, save data and navigate away
      _saveProfileData();
    }
  }

  void _previousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.ease,
    );
  }
  
  // Method to update form data from a step
  void updateFormData(Map<String, dynamic> data) {
    _formData.addAll(data);
  }

  Future<void> _saveProfileData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Add a flag to indicate profile is complete
    _formData['profileComplete'] = true;

    try {
      // Use `set` with `merge: true` to update the document without overwriting existing data like email
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(_formData, SetOptions(merge: true));

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile created successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        // The AuthGate will automatically detect the profile completion
        // and navigate to HomeScreen due to the StreamBuilder
      }

    } catch (e) {
      // Handle errors, maybe show a snackbar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save profile: $e')),
        );
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final List<Widget> steps = [
      PersonalDetailsStep(onDataChanged: updateFormData, onNext: _nextPage),
      PhysicalStep(onDataChanged: updateFormData, onNext: _nextPage, onBack: _previousPage),
      FitnessStep(onDataChanged: updateFormData, onNext: _nextPage, onBack: _previousPage),
      HealthStep(onDataChanged: updateFormData, onNext: _nextPage, onBack: _previousPage),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Your Profile'),
        backgroundColor: Colors.black,
        elevation: 0,
        automaticallyImplyLeading: false, // Disables default back button
      ),
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            // Progress Bar and Tabs
            const SizedBox(height: 20),
            _buildProgressIndicator(),
            const SizedBox(height: 20),
            _buildTabIndicators(),
            const SizedBox(height: 30),

            // Form Pages
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                physics: const NeverScrollableScrollPhysics(), // Disable swiping
                children: steps,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    double progress = (_currentPage + 1) / _totalSteps;
    return LinearProgressIndicator(
      value: progress,
      backgroundColor: Colors.grey[800],
      valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
      minHeight: 6,
    );
  }

  Widget _buildTabIndicators() {
    final tabs = [
      {'icon': Icons.person, 'label': 'Personal'},
      {'icon': Icons.accessibility_new, 'label': 'Physical'},
      {'icon': Icons.fitness_center, 'label': 'Fitness'},
      {'icon': Icons.favorite, 'label': 'Health'},
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(tabs.length, (index) {
        bool isActive = index == _currentPage;
        return Column(
          children: [
            Icon(
              tabs[index]['icon'] as IconData,
              color: isActive ? Theme.of(context).primaryColor : Colors.grey,
            ),
            const SizedBox(height: 4),
            Text(
              tabs[index]['label'] as String,
              style: TextStyle(
                color: isActive ? Theme.of(context).primaryColor : Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        );
      }),
    );
  }
}
