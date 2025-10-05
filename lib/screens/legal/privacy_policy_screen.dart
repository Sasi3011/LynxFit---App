import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Privacy Policy")),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Text(
          """
Last updated: September 26, 2025

Your privacy is important to us. It is LynxFit's policy to respect your privacy regarding any information we may collect from you across our website, and other sites we own and operate.

1. Information We Collect
Log data: We log information about your device and how you use our app...
Personal information: We may ask for personal information, such as your name, email, and physical details, to provide our service...

2. How We Use Information
We use the information we collect to provide, maintain, and improve our services...

3. Data Security
We have measures in place to protect your information...
          """,
          style: TextStyle(color: Colors.white70, height: 1.5),
        ),
      ),
    );
  }
}
