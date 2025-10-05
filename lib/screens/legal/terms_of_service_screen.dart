import 'package:flutter/material.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Terms of Service")),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Text(
          """
Effective date: September 26, 2025

Please read these terms and conditions carefully before using Our Service.

1. Agreement to Terms
By using our app, you agree to be bound by these Terms. If you disagree with any part of the terms, then you may not access the Service.

2. Your Account
You are responsible for safeguarding your account and for any activities or actions under your account...

3. Content
Our Service allows you to post, link, store, share and otherwise make available certain information...

4. Disclaimer
The service is provided on an AS IS and AS AVAILABLE basis...
          """,
          style: TextStyle(color: Colors.white70, height: 1.5),
        ),
      ),
    );
  }
}
