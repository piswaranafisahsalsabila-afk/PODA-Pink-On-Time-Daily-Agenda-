import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/user_data_model.dart';
import 'evaluation_screen.dart';
import 'chart_screen.dart';
import 'auth_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  final FirebaseService _fb = FirebaseService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserData>(
      stream: _fb.streamUserData(),
      builder: (context, userSnap) {
        if (userSnap.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final userData = userSnap.data ?? UserData(uid: '', streak: 0, lastProgress: 0, resetHour: 0, resetMinute: 0);

        return StreamBuilder<QuerySnapshot>(
          stream: _fb.streamAgendas(),
          builder: (context, agendaSnap) {
            final List<DocumentSnapshot> docs = agendaSnap.hasData ? agendaSnap.data!.docs : [];

            // Hitung progress untuk evaluasi
            final totalAgenda = docs.length;
            final doneAgenda = docs.where((d) => (d.data() as Map)['isDone'] == true).length;
            final progress = totalAgenda == 0 ? 0.0 : (doneAgenda / totalAgenda) * 100;

            final List<Widget> screens = [
              _AgendaListTab(docs: docs, fb: _fb),
              EvaluationScreen(userData: userData, currentProgress: progress, totalDone: doneAgenda, onTimeCount: doneAgenda),
              ChartScreen(userData: userData),
            ];

            return Scaffold(
              body: screens[_currentIndex],
              bottomNavigationBar: BottomNavigationBar(
                currentIndex: _currentIndex,
                selectedItemColor: Colors.pink,
                unselectedItemColor: Colors.grey,
                type: BottomNavigationBarType.fixed,
                onTap: (index) => setState(() => _currentIndex = index),
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Agenda'),
                  BottomNavigationBarItem(icon: Icon(Icons.assignment_turned_in), label: 'Evaluasi'),
                  BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Grafik'),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _AgendaListTab extends StatelessWidget {
  final List<DocumentSnapshot> docs;
  final FirebaseService fb;

  const _AgendaListTab({required this.docs, required this.fb});

  @override
  Widget build(BuildContext context) {
    final pending = docs.where((d) => (d.data() as Map)['isDone'] == false).toList();
    final finished = docs.where((d) => (d.data() as Map)['isDone'] == true).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('PODA Agenda', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await fb.logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AuthScreen()));
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Belum Terlaksana', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.pink)),
          ...pending.map((d) => _buildCard(d, context)),
          const Divider(),
          const Text('Selesai', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
          ...finished.map((d) => _buildCard(d, context)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink,
        onPressed: () => _showFormDialog(context, null),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildCard(DocumentSnapshot doc, BuildContext context) {
    final data = doc.data() as Map<String, dynamic>;
    return Card(
      child: ListTile(
        title: Text(data['activity'] ?? '', style: TextStyle(decoration: data['isDone'] ? TextDecoration.lineThrough : null)),
        subtitle: Text('Jam: ${data['time']}'),
        leading: Checkbox(
          value: data['isDone'],
          onChanged: (_) => fb.toggleAgenda(doc.id, data['isDone']),
        ),
        trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => fb.deleteAgenda(doc.id)),
      ),
    );
  }

  void _showFormDialog(BuildContext context, DocumentSnapshot? doc) {
    final actCtrl = TextEditingController(text: doc != null ? (doc.data() as Map)['activity'] : '');
    TimeOfDay selectedTime = TimeOfDay.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: const Text('Input Agenda'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: actCtrl, decoration: const InputDecoration(labelText: 'Aktivitas')),
              const SizedBox(height: 15),
              OutlinedButton(
                onPressed: () async {
                  final t = await showTimePicker(context: context, initialTime: selectedTime);
                  if (t != null) setModalState(() => selectedTime = t);
                },
                child: Text("Jam: ${selectedTime.format(context)}"),
              )
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                fb.addAgenda(selectedTime.format(context), actCtrl.text);
                Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}