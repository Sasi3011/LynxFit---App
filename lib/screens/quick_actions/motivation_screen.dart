import 'package:flutter/material.dart';

class MotivationScreen extends StatelessWidget {
  const MotivationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Motivation"),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildQuoteOfTheDay(),
          const SizedBox(height: 24),
          _buildStoryCard(
            icon: Icons.track_changes,
            title: "Consistency is Key",
            story: "It's not about being perfect. It's about effort. And when you bring that effort every single day, that's where transformation happens. That's how change occurs."
          ),
          _buildStoryCard(
            icon: Icons.directions_run,
            title: "One Step at a Time",
            story: "Don't be afraid to start over. It's a chance to build something better this time. Every marathon begins with a single step. Take yours today."
          ),
           _buildStoryCard(
            icon: Icons.shield,
            title: "Embrace the Challenge",
            story: "Obstacles don't have to stop you. If you run into a wall, don't turn around and give up. Figure out how to climb it, go through it, or work around it."
          ),
        ],
      ),
    );
  }

  Widget _buildQuoteOfTheDay() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: const Color(0xFF2C1E10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.withOpacity(0.5)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.format_quote, color: Colors.orange, size: 32),
          SizedBox(height: 12),
          Text(
            "The body achieves what the mind believes.",
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
          SizedBox(height: 12),
          Align(
            alignment: Alignment.bottomRight,
            child: Text(
              "- Napoleon Hill",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStoryCard({required IconData icon, required String title, required String story}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.orange, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(story, style: const TextStyle(color: Colors.white70, height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

