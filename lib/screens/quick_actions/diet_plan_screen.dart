import 'package:flutter/material.dart';

class DietPlanScreen extends StatelessWidget {
  const DietPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's Meal Plan"),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildMacroSummary(),
            const SizedBox(height: 24),
            _buildMealCard(
              icon: Icons.free_breakfast,
              meal: "Breakfast",
              time: "8:00 AM",
              foods: ["Oatmeal with berries", "2 Boiled Eggs", "Black Coffee"],
              calories: 450,
            ),
            _buildMealCard(
              icon: Icons.lunch_dining,
              meal: "Lunch",
              time: "1:00 PM",
              foods: ["Grilled Chicken Salad", "Quinoa", "Olive Oil Dressing"],
              calories: 650,
            ),
            _buildMealCard(
              icon: Icons.dinner_dining,
              meal: "Dinner",
              time: "7:00 PM",
              foods: ["Baked Salmon", "Steamed Broccoli", "Sweet Potato"],
              calories: 700,
            ),
             _buildMealCard(
              icon: Icons.icecream,
              meal: "Snacks",
              time: "4:00 PM & 9:00 PM",
              foods: ["Greek Yogurt", "Handful of Almonds", "Protein Shake"],
              calories: 350,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroSummary() {
    return Card(
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: const Padding(
        padding: EdgeInsets.all(20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _MacroItem(label: "Calories", value: "2150", unit: "kcal"),
            _MacroItem(label: "Protein", value: "150", unit: "g"),
            _MacroItem(label: "Carbs", value: "200", unit: "g"),
            _MacroItem(label: "Fats", value: "80", unit: "g"),
          ],
        ),
      ),
    );
  }

  Widget _buildMealCard({required IconData icon, required String meal, required String time, required List<String> foods, required int calories}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.orange, size: 28),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(meal, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(time, style: TextStyle(color: Colors.grey[400])),
                  ],
                ),
                const Spacer(),
                Text("$calories kcal", style: const TextStyle(color: Colors.orange, fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(color: Colors.grey, height: 24),
            ...foods.map((food) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                   const Icon(Icons.check, color: Colors.green, size: 16),
                   const SizedBox(width: 8),
                   Text(food, style: const TextStyle(color: Colors.white70, fontSize: 16)),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }
}

class _MacroItem extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  const _MacroItem({required this.label, required this.value, required this.unit});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 14)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(unit, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
      ],
    );
  }
}

