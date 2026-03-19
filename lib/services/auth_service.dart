import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream for auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ─────────────────────────────────────────
  // REGISTER
  // ─────────────────────────────────────────
  Future<String?> registerUser({
    required String name,
    required String email,
    required String password,
    required String role,
    String universityId = '',
  }) async {
    try {
      // Create account in Firebase Auth
      final authResult = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Get UID safely
      final uid = authResult.user?.uid;
      if (uid == null) return 'Registration failed. Try again.';

      // Save user info to Firestore
      await _firestore.collection('users').doc(uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'role': role,
        'university_id': universityId.trim(),
        'points': 0,
        'total_rm_earned': 0.0,
        'total_items_recycled': 0,
        'created_at': FieldValue.serverTimestamp(),
        'status': 'active',
      });

      return null; // null = success
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'weak-password':
          return 'Password is too weak. Use at least 6 characters.';
        case 'email-already-in-use':
          return 'This email is already registered.';
        case 'invalid-email':
          return 'Invalid email address.';
        default:
          return e.message ?? 'Registration failed. Try again.';
      }
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  // ─────────────────────────────────────────
  // LOGIN
  // ─────────────────────────────────────────
  Future<String?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      notifyListeners(); // ← MAKE SURE THIS IS HERE
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return 'No account found with this email.';
        case 'wrong-password':
          return 'Incorrect password.';
        case 'invalid-email':
          return 'Invalid email address.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'invalid-credential':
          return 'Incorrect email or password.';
        default:
          return e.message ?? 'Login failed. Try again.';
      }
    } catch (e) {
      return 'Something went wrong: $e';
    }
  }

  // ─────────────────────────────────────────
  // LOGOUT
  // ─────────────────────────────────────────
  Future<void> logout() async {
    await _auth.signOut();
    notifyListeners();
  }

  // ─────────────────────────────────────────
  // GET USER ROLE
  // ─────────────────────────────────────────
  Future<String> getUserRole() async {
    try {
      if (currentUser == null) return 'user';

      final doc =
          await _firestore.collection('users').doc(currentUser!.uid).get();

      if (doc.exists) {
        final data = doc.data();
        if (data != null && data.containsKey('role')) {
          return data['role'].toString();
        }
      }
      return 'user';
    } catch (e) {
      return 'user';
    }
  }

  // ─────────────────────────────────────────
  // GET USER DATA
  // ─────────────────────────────────────────
  Future<Map<String, dynamic>?> getUserData() async {
    try {
      if (currentUser == null) return null;

      final doc =
          await _firestore.collection('users').doc(currentUser!.uid).get();

      return doc.exists ? doc.data() : null;
    } catch (e) {
      return null;
    }
  }

  // ─────────────────────────────────────────
  // STREAM USER DATA (real-time)
  // ─────────────────────────────────────────
  Stream<DocumentSnapshot>? getUserStream() {
    if (currentUser == null) return null;
    return _firestore.collection('users').doc(currentUser!.uid).snapshots();
  }
}
