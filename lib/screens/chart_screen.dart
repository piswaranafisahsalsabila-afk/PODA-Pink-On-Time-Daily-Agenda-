import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/user_data_model.dart';

class ChartScreen extends StatelessWidget {
  final UserData userData;

  const ChartScreen({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    // Data dummy - di masa depan bisa dihubungkan ke koleksi 'history' di Firestore
    final List<double> historyProgress = [75.0, 85.0, 90.0, 65.0, 82.0, 88.0, 95.0];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grafik & Streak', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.pink,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Streak
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.pink.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.pink.shade200),
              ),
              child: Column(
                children: [
                  const Text('🔥 STREAK PRODUKTIFMU 🔥',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.pink, letterSpacing: 1.2)),
                  const SizedBox(height: 12),
                  Text('${userData.streak} Hari Beruntun!',
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.pink)),
                  const SizedBox(height: 8),
                  Text(
                    userData.streak >= 3
                        ? 'Luar biasa! Pertahankan konsistensimu, Sobat PODA! 🚀'
                        : 'Ayo mulai bangun kebiasaan positifmu hari ini! ✨',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontStyle: FontStyle.italic),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            const Text('Grafik Perkembangan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.pink)),
            const SizedBox(height: 20),

            // Line Chart
            Container(
              height: 250,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 10, offset: const Offset(0, 4))]
              ),
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 20),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) => Text('H-${value.toInt() + 1}',
                            style: const TextStyle(fontSize: 10, color: Colors.grey)),
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) => Text('${value.toInt()}%',
                            style: const TextStyle(fontSize: 10, color: Colors.grey)),
                        interval: 20,
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: historyProgress.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
                      isCurved: true,
                      color: Colors.pink,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(show: true, color: Colors.pink.withOpacity(0.1)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}