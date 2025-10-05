import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'login_screen.dart';
import 'profile_creation_screen.dart';
import 'screens/main/main_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        // User not logged in → go to Login
        if (!authSnapshot.hasData) {
          return const LoginScreen();
        }

        // User logged in → check Firestore profile
        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(authSnapshot.data!.uid)
              .snapshots(),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (userSnapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Text('Error: ${userSnapshot.error}'),
                ),
              );
            }

            // No user doc found → treat as not logged in
            if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
              return const LoginScreen();
            }

            final userData =
                userSnapshot.data!.data() as Map<String, dynamic>? ?? {};

            final isProfileComplete = userData['profileComplete'] ?? false;

            if (isProfileComplete) {
              // Profile complete → go to Main screen with navigation
              return const MainScreen();
            } else {
              // Profile incomplete → go to profile creation
              return const ProfileCreationScreen();
            }
          },
        );
      },
    );
  }
}
