import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/app_exception.dart';
import '../utils/date_helper.dart';
import 'notification_service.dart';

class AuthService {
  static final _auth = FirebaseAuth.instance;

  static String _message(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Password minimal 6 karakter.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      default:
        return 'Terjadi kesalahan ($code).';
    }
  }

  static Future<void> register({
    required String name,
    required String email,
    required String password,
    required String skinGoal,
    required int budget,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);

      await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
        'name': name,
        'email': email,
        'skinGoal': skinGoal,
        'budget': budget,
        'cycleStart': ymd(DateTime.now()),
        'pauseUntil': null,
        'pauseStart': null,
        'doneDates': <String>[],
        'reminderHour': 20,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException catch (e) {
      throw AppException(_message(e.code));
    } on FirebaseException catch (e) {
      throw AppException('Gagal menyimpan profil: ${e.message ?? e.code}');
    }
  }

  static Future<void> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw AppException(_message(e.code));
    }
  }

  static Future<void> logout() async {
    await NotificationService.cancelAll();
    await _auth.signOut();
  }
}
