import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  _UserProfileScreenState createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  bool _isLoading = true;
  Map<String, dynamic> _userData = {};
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = FirebaseAuth.instance.currentUser;
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (_currentUser == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(_currentUser!.uid).get();
      if (doc.exists && doc.data() != null) {
        if (mounted) {
          setState(() {
            _userData = doc.data()!;
          });
        }
      }
    } catch (e) {
      // Handle error
    } finally {
      if(mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 20.0),
              child: Column(
                children: [
                  _buildProfileHeader(_currentUser),
                  const SizedBox(height: 30),
                  _buildStatsGrid(),
                  const SizedBox(height: 30),
                  _buildAchievementsSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileHeader(User? user) {
    return Column(
      children: [
        // --- CHANGE: Replaced NetworkImage with a constant Icon ---
        CircleAvatar(
          radius: 50,
          backgroundColor: Colors.grey[800],
          child: const Icon(
            Icons.person,
            size: 60,
            color: Colors.orange,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          _userData['fullName'] ?? user?.displayName ?? 'Lynx User',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          "@${_userData['nickname'] ?? 'lynxfit_user'}",
          style: TextStyle(fontSize: 16, color: Colors.grey[400]),
        ),
         if (_userData['biography'] != null && _userData['biography'].isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 12.0),
            child: Text(
              _userData['biography'],
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.white70, height: 1.5),
            ),
          ),
      ],
    );
  }
  
  Widget _buildStatsGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem("Workouts", "124"),
          _buildStatItem("Challenges", "12"),
          _buildStatItem("Points", "12K"),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.orange),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(color: Colors.grey[400], fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildAchievementsSection() {
    final achievements = [
      {'icon': '🏃', 'title': 'Marathon Ready', 'desc': 'Completed the Marathon Prep challenge.'},
      {'icon': '💧', 'title': 'Hydration Hero', 'desc': 'Logged water intake for 30 days straight.'},
      {'icon': '👑', 'title': 'Consistency King', 'desc': 'Worked out 5 times a week for a month.'},
      {'icon': '💪', 'title': 'Core Crusher', 'desc': 'Finished the 7-Day Core Strength challenge.'},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Achievements & Badges",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.9, // Reduced from 1.2 to give more height
            ),
            itemCount: achievements.length,
            itemBuilder: (context, index) {
              final achievement = achievements[index];
              return _buildAchievementCard(
                achievement['icon']!,
                achievement['title']!,
                achievement['desc']!,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementCard(String icon, String title, String description) {
    return Card(
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(12.0), // Reduced padding
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 24, // Reduced from 28
              backgroundColor: Colors.grey[800],
              child: Text(icon, style: const TextStyle(fontSize: 24)), // Reduced font size
            ),
            const SizedBox(height: 8), // Reduced spacing
            Expanded( // Wrap text content in Expanded
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), // Reduced font size
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[400], fontSize: 11), // Reduced font size
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

