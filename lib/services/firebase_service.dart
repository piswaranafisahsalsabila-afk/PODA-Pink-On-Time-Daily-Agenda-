import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_data_model.dart';
import 'notification_service.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  // 1. Metode Login (PENTING)
  Future<UserCredential> login(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // 2. Metode Register (PENTING)
  Future<UserCredential> register(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  // 3. Metode Reset Daily Loop (PENTING)
  Future<void> resetDailyLoop(double currentProgress, int currentStreak) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    // Update DB
    await _db.collection('users').doc(uid).update({
      'streak': (currentProgress >= 80.0) ? currentStreak + 1 : 0,
      'lastProgress': 0.0,
    });

    // Reset Agenda
    final agendaSnapshot = await _db.collection('users').doc(uid).collection('agendas').get();
    for (var doc in agendaSnapshot.docs) {
      await doc.reference.update({'isDone': false});
    }
  }

  // Metode lainnya yang diperlukan
  Stream<UserData> streamUserData() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return _db.collection('users').doc(uid).snapshots().map((snap) {
      final data = snap.data() ?? {};
      return UserData(
        uid: uid,
        streak: (data['streak'] ?? 0) as int,
        lastProgress: (data['lastProgress'] ?? 0.0).toDouble(),
        resetHour: (data['resetHour'] ?? 23) as int,
        resetMinute: (data['resetMinute'] ?? 0) as int,
      );
    });
  }

  Stream<QuerySnapshot> streamAgendas() {
    final uid = _auth.currentUser?.uid;
    return uid == null ? const Stream.empty() : _db.collection('users').doc(uid).collection('agendas').snapshots();
  }

  Future<void> saveInitialSetup(int h, int m) async {
    final uid = _auth.currentUser?.uid;
    await _db.collection('users').doc(uid!).set({'resetHour': h, 'resetMinute': m, 'streak': 0}, SetOptions(merge: true));
  }

  Future<void> addAgenda(String time, String activity) async {
    final uid = _auth.currentUser?.uid;
    await _db.collection('users').doc(uid!).collection('agendas').add({'time': time, 'activity': activity, 'isDone': false});
  }

  Future<void> toggleAgenda(String id, bool status) async {
    final uid = _auth.currentUser?.uid;
    await _db.collection('users').doc(uid!).collection('agendas').doc(id).update({'isDone': !status});
  }

  Future<void> deleteAgenda(String id) async {
    final uid = _auth.currentUser?.uid;
    await _db.collection('users').doc(uid!).collection('agendas').doc(id).delete();
  }

  Future<void> logout() async => await _auth.signOut();
}