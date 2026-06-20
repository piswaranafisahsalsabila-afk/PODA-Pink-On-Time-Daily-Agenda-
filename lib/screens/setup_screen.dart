import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import 'home_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  TimeOfDay _selectedTime = const TimeOfDay(hour: 23, minute: 0);
  final _fbService = FirebaseService();
  bool _isLoading = false; // Tambahkan indikator loading

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Kunci Jam Reset Harianmu',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.pink)),
            const SizedBox(height: 10),
            const Text('Setiap orang punya jam tidur & evaluasi yang berbeda. Tentukan waktumu sendiri!',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 40),

            // Tombol Time Picker
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                side: BorderSide(color: Colors.pink.shade200),
              ),
              onPressed: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: _selectedTime,
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                    child: child!,
                  ),
                );
                if (picked != null) setState(() => _selectedTime = picked);
              },
              icon: const Icon(Icons.alarm, color: Colors.pink),
              label: Text('Jam Reset: ${_selectedTime.format(context)}',
                  style: const TextStyle(fontSize: 18, color: Colors.pink, fontWeight: FontWeight.bold)),
            ),

            const SizedBox(height: 50),

            // Tombol Simpan
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  minimumSize: const Size(double.infinity, 50)
              ),
              onPressed: _isLoading ? null : () async {
                setState(() => _isLoading = true);

                // Simpan ke Firebase
                await _fbService.saveInitialSetup(_selectedTime.hour, _selectedTime.minute);

                if (mounted) {
                  Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const MainNavigationScreen())
                  );
                }
              },
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Mulai Petualangan Produktif', style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}