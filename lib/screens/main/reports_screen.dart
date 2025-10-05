import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  _ReportsScreenState createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedPeriod = 'Last 7 days';
  final List<String> _periods = ['Last 7 days', 'Last 30 days', 'Last 6 months', 'All time'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Reports & Health Logs", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          children: [
            _buildPeriodSelector(),
            const SizedBox(height: 24),
            _buildChartCard("Weight", "Stable", _buildWeightChart()),
            const SizedBox(height: 16),
            _buildChartCard("Calories", "Balanced", _buildCaloriesChart()),
            const SizedBox(height: 16),
            _buildChartCard("Workouts", "Consistent", _buildWorkoutsChart()),
            const SizedBox(height: 16),
            _buildChartCard("Stress Levels", "Managed", _buildStressChart()),
            const SizedBox(height: 16),
            _buildChartCard("Sleep", "Good", _buildSleepChart()),
            const SizedBox(height: 24),
            _buildActivityLogs(),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: Colors.grey[800]!)
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedPeriod,
          isExpanded: true,
          dropdownColor: Colors.grey[850],
          icon: const Icon(Icons.arrow_drop_down_rounded, color: Colors.orange),
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
          items: _periods.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: (newValue) {
            setState(() {
              _selectedPeriod = newValue!;
            });
          },
        ),
      ),
    );
  }

  Widget _buildChartCard(String title, String status, Widget chart) {
    return Card(
      color: Colors.grey[900],
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(status, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(height: 200, child: chart),
          ],
        ),
      ),
    );
  }

  // --- Chart Widgets using fl_chart ---

  Widget _buildWeightChart() {
    return LineChart(
      LineChartData(
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, getTitlesWidget: (value, meta) => Text("${value.toInt()}kg", style: const TextStyle(color: Colors.grey, fontSize: 10)))),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) => Text(['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][value.toInt()], style: const TextStyle(color: Colors.grey, fontSize: 10))))
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: const [
              FlSpot(0, 70), FlSpot(1, 70.2), FlSpot(2, 69.8), FlSpot(3, 69.5),
              FlSpot(4, 69.7), FlSpot(5, 69.6), FlSpot(6, 69.4),
            ],
            isCurved: true,
            color: Colors.orange,
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: FlDotData(show: true),
            belowBarData: BarAreaData(show: false),
          ),
        ],
      ),
    );
  }

  Widget _buildCaloriesChart() {
     return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, getTitlesWidget: (value, meta) => Text("${value.toInt()}00", style: const TextStyle(color: Colors.grey, fontSize: 10)))),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) => Text(['M', 'T', 'W', 'T', 'F', 'S', 'S'][value.toInt()], style: const TextStyle(color: Colors.grey, fontSize: 10))))
        ),
        barGroups: [
          _makeGroupData(0, 19, 23), _makeGroupData(1, 21, 22), _makeGroupData(2, 18, 24),
          _makeGroupData(3, 22, 25), _makeGroupData(4, 20, 21), _makeGroupData(5, 23, 26),
          _makeGroupData(6, 19, 20),
        ],
      ),
    );
  }

  BarChartGroupData _makeGroupData(int x, double y1, double y2) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(toY: y1, color: Colors.orange, width: 7, borderRadius: BorderRadius.circular(4)),
        BarChartRodData(toY: y2, color: Colors.deepOrange.shade300, width: 7, borderRadius: BorderRadius.circular(4)),
      ],
    );
  }

  Widget _buildWorkoutsChart() {
    return LineChart(
      LineChartData(
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, getTitlesWidget: (value, meta) => Text("${value.toInt()}min", style: const TextStyle(color: Colors.grey, fontSize: 10)))),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) => Text(['M', 'T', 'W', 'T', 'F', 'S', 'S'][value.toInt()], style: const TextStyle(color: Colors.grey, fontSize: 10))))
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: const [
              FlSpot(0, 45), FlSpot(1, 60), FlSpot(2, 40), FlSpot(3, 80),
              FlSpot(4, 55), FlSpot(5, 75), FlSpot(6, 30),
            ],
            isCurved: true,
            color: Colors.orange,
            barWidth: 4,
          ),
        ],
      ),
    );
  }
  
  Widget _buildStressChart() {
     return LineChart(
      LineChartData(
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, getTitlesWidget: (value, meta) => Text("${value.toInt()}/10", style: const TextStyle(color: Colors.grey, fontSize: 10)))),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) => Text(['M', 'T', 'W', 'T', 'F', 'S', 'S'][value.toInt()], style: const TextStyle(color: Colors.grey, fontSize: 10))))
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: const [
              FlSpot(0, 4), FlSpot(1, 5), FlSpot(2, 3), FlSpot(3, 6),
              FlSpot(4, 4), FlSpot(5, 7), FlSpot(6, 5),
            ],
            isCurved: true,
            color: Colors.grey[400],
            barWidth: 4,
          ),
        ],
      ),
    );
  }

  Widget _buildSleepChart() {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, getTitlesWidget: (value, meta) => Text("${value.toInt()}h", style: const TextStyle(color: Colors.grey, fontSize: 10)))),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) => Text(['M', 'T', 'W', 'T', 'F', 'S', 'S'][value.toInt()], style: const TextStyle(color: Colors.grey, fontSize: 10))))
        ),
        barGroups: [
          _makeSleepData(0, 7), _makeSleepData(1, 8), _makeSleepData(2, 6.5),
          _makeSleepData(3, 7.5), _makeSleepData(4, 7), _makeSleepData(5, 8.5),
          _makeSleepData(6, 7),
        ],
      ),
    );
  }
  
  BarChartGroupData _makeSleepData(int x, double y) {
    return BarChartGroupData(x: x, barRods: [BarChartRodData(toY: y, color: Colors.orange, width: 20, borderRadius: BorderRadius.circular(4))]);
  }


  Widget _buildActivityLogs() {
    final logs = [
      {'icon': Icons.fitness_center, 'title': 'Morning Strength Training', 'desc': 'Completed 45 mins, 3 sets of 12 reps.', 'time': 'Today, 8:00 AM'},
      {'icon': Icons.restaurant, 'title': 'Lunch', 'desc': 'Greek salad with quinoa, 450 kcal.', 'time': 'Today, 12:30 PM'},
      {'icon': Icons.monitor_weight, 'title': 'Weight Check', 'desc': 'Current: 69.6 kg (down 0.2 kg).', 'time': 'Today, 7:30 AM'},
      {'icon': Icons.directions_run, 'title': 'Evening Cardio - Running', 'desc': '5km run at a moderate pace.', 'time': 'Yesterday, 6:00 PM'},
      {'icon': Icons.bed, 'title': 'Sleep Tracking', 'desc': '8h 15m, 92% sleep quality.', 'time': 'Yesterday, 10:30 PM'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Activity Logs", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        // --- UI ENHANCEMENT: Using a Card for better visual structure ---
        Card(
           color: Colors.grey[900],
           elevation: 4,
           shadowColor: Colors.black.withOpacity(0.5),
           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
           child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            itemCount: logs.length,
            separatorBuilder: (context, index) => Divider(color: Colors.grey[800], indent: 60),
            itemBuilder: (context, index) {
              final log = logs[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.grey[800],
                  child: Icon(log['icon'] as IconData, color: Colors.orange, size: 24),
                ),
                title: Text(log['title'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: Text("${log['desc']}", style: TextStyle(color: Colors.grey[400])),
                trailing: Text(log['time'] as String, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
              );
            },
          ),
        ),
      ],
    );
  }
}

