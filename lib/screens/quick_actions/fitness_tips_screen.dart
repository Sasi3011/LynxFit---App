import 'package:flutter/material.dart';

class FitnessTipsScreen extends StatelessWidget {
  const FitnessTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tips = [
      {
        'title': 'The Importance of Hydration', 'category': 'Nutrition', 'desc': 'Learn why water is crucial for performance.',
        'imageUrl': 'https://picsum.photos/400/300?random=1'
      },
      {
        'title': 'Mastering the Perfect Squat Form', 'category': 'Workout', 'desc': 'Avoid common mistakes and maximize your gains.',
        'imageUrl': 'https://picsum.photos/400/300?random=2'
      },
      {
        'title': 'Mindful Stretching for Recovery', 'category': 'Mindfulness', 'desc': 'Improve flexibility and reduce muscle soreness.',
        'imageUrl': 'https://picsum.photos/400/300?random=3'
      },
       {
        'title': 'Fueling Your Body: Pre-Workout Meals', 'category': 'Nutrition', 'desc': 'What to eat before you train for optimal energy.',
        'imageUrl': 'https://picsum.photos/400/300?random=4'
      },
      {
        'title': 'Building Core Strength', 'category': 'Workout', 'desc': 'Essential exercises for a strong and stable core.',
        'imageUrl': 'https://picsum.photos/400/300?random=5'
      },
      {
        'title': 'Sleep and Recovery', 'category': 'Recovery', 'desc': 'Why quality sleep is your secret weapon for fitness gains.',
        'imageUrl': 'https://picsum.photos/400/300?random=6'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Fitness Tips & Articles"),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: tips.length,
        itemBuilder: (context, index) {
          final tip = tips[index];
          return _buildTipCard(
            title: tip['title']!,
            category: tip['category']!,
            description: tip['desc']!,
            imageUrl: tip['imageUrl']!,
          );
        },
      ),
    );
  }

  Widget _buildTipCard({required String title, required String category, required String description, required String imageUrl}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.bottomLeft,
        children: [
          Image.network(
            imageUrl,
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                height: 200,
                color: Colors.grey[800],
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.orange),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) => Container(
              height: 200,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.orange.withOpacity(0.3), Colors.orange.withOpacity(0.1)],
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.fitness_center, size: 48, color: Colors.orange),
                    SizedBox(height: 8),
                    Text('Fitness Tip', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Stay Motivated!', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),
          Container(
            height: 200,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                 Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(category, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(height: 8),
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                Text(description, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

