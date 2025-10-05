import 'package:flutter/material.dart';

class ComparisonDetailsScreen extends StatelessWidget {
  const ComparisonDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Comparison Details"),
        backgroundColor: Colors.black,
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            "A detailed, side-by-side comparison of your progress photos and metrics will be shown here.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 18),
          ),
        ),
      ),
    );
  }
}
