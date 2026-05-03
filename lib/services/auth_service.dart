import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  Future<UserCredential> register(
      String email, String password, String name) async {
    final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    await credential.user?.updateDisplayName(name);
    await _db
        .collection('users')
        .doc(credential.user!.uid)
        .set({'displayName': name, 'email': email.trim(), 'createdAt': FieldValue.serverTimestamp(), 'language': 'en', 'enabledTaskIds': _defaultEnabledIds});
    return credential;
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() => _auth.signOut();

  List<String> get _defaultEnabledIds => [
        'fajr_sunnah', 'dhuhr_sunnah_before', 'dhuhr_sunnah_after',
        'maghrib_sunnah', 'isha_sunnah', 'witr', 'duha',
        'morning_adhkar', 'evening_adhkar', 'ayat_kursi', 'sleep_dua',
        'quran_daily', 'miswak',
        'fast_monday', 'fast_thursday',
        'kahf_friday', 'ghusl_friday',
        'white_day_13', 'white_day_14', 'white_day_15',
      ];
}
