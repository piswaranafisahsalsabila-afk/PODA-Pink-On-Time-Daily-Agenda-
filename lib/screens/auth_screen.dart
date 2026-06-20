import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import 'setup_screen.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _fbService = FirebaseService();
  bool _isLogin = true;
  bool _isLoading = false;

  void _submit() async {
    if (_emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      _showError("Email dan Password tidak boleh kosong!");
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (_isLogin) {
        await _fbService.login(_emailCtrl.text.trim(), _passCtrl.text.trim());
        if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainNavigationScreen()));
      } else {
        await _fbService.register(_emailCtrl.text.trim(), _passCtrl.text.trim());
        if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SetupScreen()));
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_isLogin ? 'Selamat Datang Kembali!' : 'Buat Akun PODA',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.pink)),
            const SizedBox(height: 30),
            TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: _passCtrl, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()), obscureText: true),
            const SizedBox(height: 30),

            _isLoading
                ? const CircularProgressIndicator(color: Colors.pink)
                : ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, minimumSize: const Size(double.infinity, 50)),
              onPressed: _submit,
              child: Text(_isLogin ? 'Login' : 'Daftar', style: const TextStyle(color: Colors.white)),
            ),

            TextButton(
              onPressed: () => setState(() => _isLogin = !_isLogin),
              child: Text(_isLogin ? 'Belum punya akun? Daftar' : 'Sudah punya akun? Login'),
            ),
          ],
        ),
      ),
    );
  }
}