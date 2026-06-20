import 'package:flutter/material.dart';
import '../models/user_data_model.dart';
import '../services/firebase_service.dart';

class EvaluationScreen extends StatefulWidget {
  final UserData userData;
  final double currentProgress;
  final int totalDone;
  final int onTimeCount;

  const EvaluationScreen({
    super.key,
    required this.userData,
    required this.currentProgress,
    required this.totalDone,
    this.onTimeCount = 0,
  });

  @override
  State<EvaluationScreen> createState() => _EvaluationScreenState();
}

class _EvaluationScreenState extends State<EvaluationScreen> {
  bool _isResetting = false;

  double get _displayProgress =>
      widget.currentProgress >= 80.0 ? 100.0 : widget.currentProgress;

  double get _onTimePercentage =>
      widget.totalDone == 0
          ? 0.0
          : (widget.onTimeCount / widget.totalDone) * 100;

  double get _latePercentage =>
      widget.totalDone == 0 ? 0.0 : 100.0 - _onTimePercentage;

  Widget _buildBar(String label, double value, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          "${value.toStringAsFixed(0)}%",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          width: 50,
          height: value * 2, // max 200 px saat 100%
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 8),
        Text(label),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24.0,
        vertical: 20.0,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const Text(
                    "Perbandingan Progress",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 30),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildBar(
                        'Kemarin',
                        widget.userData.lastProgress.clamp(0.0, 100.0),
                        Colors.grey,
                      ),
                      _buildBar(
                        'Hari Ini',
                        _displayProgress.clamp(0.0, 100.0),
                        Colors.pink,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Text(
                    "Tepat Waktu: ${_onTimePercentage.toStringAsFixed(1)}%",
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),

                  Text(
                    "Terlambat: ${_latePercentage.toStringAsFixed(1)}%",
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 40),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pink,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _isResetting
                ? null
                : () async {
              setState(() => _isResetting = true);

              await FirebaseService().resetDailyLoop(
                widget.currentProgress,
                widget.userData.streak,
              );

              if (mounted) {
                setState(() => _isResetting = false);
              }
            },
            child: _isResetting
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
                : const Text(
              'Reset Siklus Harian',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}