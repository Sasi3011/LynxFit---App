import 'package:flutter/material.dart';

// Convert to a StatefulWidget to manage points and redeemed state
class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  _ChallengesScreenState createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  // --- STATE VARIABLES ---
  int _userPoints = 12345;
  final List<String> _redeemedRewards = [];

  // Dummy data with integer points for calculations
  final rewards = [
    {'icon': '🎁', 'title': '50% Off LynxFit', 'points': 5000},
    {'icon': '📖', 'title': 'Exclusive Workout Guide', 'points': 2000},
    {'icon': '💧', 'title': 'Branded Water Bottle', 'points': 3500},
    {'icon': '👕', 'title': '15% Off Apparel Store', 'points': 2500},
  ];

  final completedChallenges = [
    {'title': 'Daily Stretch Routine', 'points': '+1000'},
    {'title': 'Hydration Tracker', 'points': '+750'},
    {'title': 'Mindful Eating Week', 'points': '+1200'},
    {'title': 'Morning Run Challenge', 'points': '+1500'},
    {'title': 'Sleep Well Challenge', 'points': '+800'},
    {'title': 'No Sugar Week', 'points': '+2000'},
    {'title': 'Digital Detox Day', 'points': '+500'},
  ];

  void _showRedeemDialog(BuildContext context, String rewardTitle, int cost) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2a2a2a),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            "Redeem Reward",
            style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
          ),
          content: Text("Are you sure you want to spend $cost points on '$rewardTitle'?", style: const TextStyle(color: Colors.white)),
          actions: <Widget>[
            TextButton(
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: const Text("Redeem"),
              onPressed: () {
                // --- UPDATE STATE LOGIC ---
                setState(() {
                  _userPoints -= cost;
                  _redeemedRewards.add(rewardTitle);
                });
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("$rewardTitle redeemed successfully!"), backgroundColor: Colors.green),
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Challenges & Rewards", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPointsBar(),
            const SizedBox(height: 24),
            _buildSectionHeader("Active Challenges"),
            const SizedBox(height: 16),
            _buildActiveChallengesList(),
            const SizedBox(height: 24),
            _buildSectionHeader("Available Rewards"),
            const SizedBox(height: 16),
            _buildRewardsGrid(context, rewards, _showRedeemDialog),
            const SizedBox(height: 24),
            _buildSectionHeader("Completed Challenges"),
            const SizedBox(height: 16),
            _buildCompletedChallengesList(completedChallenges),
          ],
        ),
      ),
    );
  }

  Widget _buildPointsBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF2C1E10),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.orange.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.monetization_on, color: Colors.orange, size: 28),
          const SizedBox(width: 12),
          Text(
            _userPoints.toString(), // Display state variable
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            "Points",
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildActiveChallengesList() {
    final activeChallenges = [
      {'icon': '💪', 'title': '7-Day Core Strength', 'desc': 'Build a stronger core.', 'points': '+1500', 'progress': 0.7},
      {'icon': '🏃', 'title': 'March Marathon Prep', 'desc': 'Follow the plan.', 'points': '+5000', 'progress': 0.25},
      {'icon': '🧘', 'title': '30-Day Yoga Journey', 'desc': 'Improve flexibility.', 'points': '+3000', 'progress': 0.5},
      {'icon': '💧', 'title': 'Hydration Hero', 'desc': 'Drink 8 glasses daily.', 'points': '+500', 'progress': 0.9},
      {'icon': '🍎', 'title': 'Clean Eating Week', 'desc': 'No processed foods.', 'points': '+1200', 'progress': 0.1},
      {'icon': '🚶', 'title': '10k Steps a Day', 'desc': 'Stay active all day.', 'points': '+1000', 'progress': 0.8},
    ];

    return SizedBox(
      height: 220, // Increased height to prevent overflow
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: activeChallenges.length,
        itemBuilder: (context, index) {
          final challenge = activeChallenges[index];
          return ActiveChallengeCard(
            icon: challenge['icon'] as String,
            title: challenge['title'] as String,
            description: challenge['desc'] as String,
            points: challenge['points'] as String,
            progress: challenge['progress'] as double,
          );
        },
      ),
    );
  }
  
  Widget _buildRewardsGrid(BuildContext context, List<Map<String, Object>> rewards, Function(BuildContext, String, int) showRedeemDialog) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.75, // Further reduced to give even more height
      ),
      itemCount: rewards.length,
      itemBuilder: (context, index) {
        final reward = rewards[index];
        final String title = reward['title'] as String;
        final int cost = reward['points'] as int;
        final bool isRedeemed = _redeemedRewards.contains(title);
        final bool canAfford = _userPoints >= cost;

        return Card(
          color: Colors.grey[900],
          elevation: 3,
          shadowColor: Colors.black.withOpacity(0.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(12.0), // Reduced padding
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              mainAxisSize: MainAxisSize.min, // Use minimum space needed
              children: [
                CircleAvatar(
                  radius: 20, // Reduced from 24
                  backgroundColor: Colors.grey[800],
                  child: Text(reward['icon'] as String, style: const TextStyle(fontSize: 20)), // Reduced font size
                ),
                const SizedBox(height: 6), // Reduced spacing
                Expanded( // Wrap the middle content in Expanded
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis,), // Further reduced font size
                      const SizedBox(height: 2), // Reduced spacing
                      Text("$cost Points", style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w600, fontSize: 11)), // Further reduced font size
                    ],
                  ),
                ),
                const SizedBox(height: 6), // Reduced spacing
                SizedBox(
                  width: double.infinity,
                  height: 32, // Reduced button height
                  child: ElevatedButton(
                    onPressed: (isRedeemed || !canAfford) ? null : () => showRedeemDialog(context, title, cost),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isRedeemed ? Colors.green : Colors.grey[800],
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: isRedeemed ? Colors.green.withOpacity(0.5) : Colors.grey[850],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), // Reduced border radius
                      padding: const EdgeInsets.symmetric(vertical: 8), // Reduced padding
                    ),
                    child: Text(isRedeemed ? "Redeemed" : "Redeem", style: const TextStyle(fontSize: 12)), // Reduced font size
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCompletedChallengesList(List<Map<String, String>> challenges) {
    // --- UI ENHANCEMENT: Using a Card for consistency ---
    return Card(
      color: Colors.grey[900],
      elevation: 3,
      shadowColor: Colors.black.withOpacity(0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: List.generate(challenges.length, (index) {
            final challenge = challenges[index];
            final isLastItem = index == challenges.length - 1;
            return Padding(
              padding: EdgeInsets.only(bottom: isLastItem ? 0 : 16.0),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 28),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(challenge['title']!, style: const TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                  Text(
                    challenge['points']!,
                    style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

class ActiveChallengeCard extends StatefulWidget {
  final String icon;
  final String title;
  final String description;
  final String points;
  final double progress;

  const ActiveChallengeCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.points,
    required this.progress,
  });

  @override
  _ActiveChallengeCardState createState() => _ActiveChallengeCardState();
}

class _ActiveChallengeCardState extends State<ActiveChallengeCard> {
  bool _isJoined = false;

  void _joinChallenge() {
    setState(() {
      _isJoined = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("You have joined the '${widget.title}' challenge!"), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    // --- RESPONSIVE FIX: Card width is a percentage of the screen width ---
    final cardWidth = MediaQuery.of(context).size.width * 0.7;

    return Card(
      color: Colors.grey[900],
      elevation: 3,
      shadowColor: Colors.black.withOpacity(0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.only(right: 16),
      child: Container(
        width: cardWidth,
        padding: const EdgeInsets.all(12.0), // Reduced padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Use minimum space needed
          children: [
            CircleAvatar(
              backgroundColor: Colors.grey[800],
              radius: 20, // Slightly smaller avatar
              child: Text(widget.icon, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(height: 6), // Further reduced spacing
            Text(widget.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis), // Reduced font size
            const SizedBox(height: 3), // Further reduced spacing
            Text(widget.description, style: TextStyle(color: Colors.grey[400], fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis), // Reduced font size
            const SizedBox(height: 6), // Further reduced spacing
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: widget.progress,
                    backgroundColor: Colors.grey[800],
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
                    minHeight: 4, // Smaller progress bar
                  ),
                ),
                const SizedBox(width: 6), // Reduced spacing
                Text("${(widget.progress * 100).toInt()}%", style: const TextStyle(color: Colors.white, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 6), // Further reduced spacing
            SizedBox(
              width: double.infinity,
              height: 32, // Reduced button height
              child: ElevatedButton(
                onPressed: _isJoined ? null : _joinChallenge,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isJoined ? Colors.green : Colors.orange,
                  foregroundColor: _isJoined ? Colors.white : Colors.black,
                  disabledBackgroundColor: Colors.green.withOpacity(0.5),
                  padding: const EdgeInsets.symmetric(vertical: 8), // Reduced padding
                ),
                child: Text(
                  _isJoined ? "Joined ✓" : "Join", // Shorter text
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

