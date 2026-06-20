import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import 'auth_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final FirebaseService _fb = FirebaseService(); // Pindahkan ke atas

  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  void _navigateToNext() async {
    // Memberikan waktu agar Firebase selesai menginisialisasi user state
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    // Cek user yang login
    if (_fb.currentUser != null) {
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainNavigationScreen())
      );
    } else {
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AuthScreen())
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Tambahkan animasi atau CircularProgressIndicator agar user tahu aplikasi sedang memuat
            const Text('PODA', style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.pink, letterSpacing: 2)),
            const SizedBox(height: 10),
            const Text('Pink on-time daily agenda', style: TextStyle(fontSize: 18, fontStyle: FontStyle.italic, color: Colors.pinkAccent)),
            const SizedBox(height: 30),
            const CircularProgressIndicator(color: Colors.pink), // Indikator Loading
          ],
        ),
      ),
    );
  }
}