import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<String?> registerUser({
    required String email,
    required String password,
    required String name,
    required String role,
    String? universityId,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'name': name,
        'email': email,
        'role': role,
        'university_id': universityId ?? '',
        'points': 0,
        'total_items_recycled': 0,
        'created_at': FieldValue.serverTimestamp(),
        'status': 'active',
      });

      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        return 'The password is too weak.';
      } else if (e.code == 'email-already-in-use') {
        return 'An account already exists for that email.';
      } else {
        return e.message ?? 'Registration failed';
      }
    } catch (e) {
      return 'An error occurred: $e';
    }
  }

  Future<String?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return 'No user found with this email.';
      } else if (e.code == 'wrong-password') {
        return 'Wrong password provided.';
      } else {
        return e.message ?? 'Login failed';
      }
    } catch (e) {
      return 'An error occurred: $e';
    }
  }

  Future<void> logout() async {
    try {
      print('🔓 Logging out user: ${currentUser?.email}');
      await _auth.signOut();
      print('✅ Logout successful');
      notifyListeners();
    } catch (e) {
      print('❌ Logout error: $e');
      try {
        await _auth.signOut();
      } catch (e2) {
        print('❌ Force logout error: $e2');
      }
      notifyListeners();
      rethrow;
    }
  }

  Future<String?> resetPassword({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return 'No account found with this email address.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        default:
          return 'Something went wrong. Please try again.';
      }
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  Future<String> getUserRole() async {
    try {
      if (currentUser == null) {
        print('🔍 DEBUG: No current user logged in');
        return 'user';
      }

      print('🔍 DEBUG: Getting role for user UID: ${currentUser!.uid}');
      print('🔍 DEBUG: User email: ${currentUser!.email}');

      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(currentUser!.uid)
          .get();

      if (userDoc.exists) {
        final role = userDoc.get('role') ?? 'user';
        print('✅ DEBUG: User role from Firestore: "$role"');
        print('📊 DEBUG: Full user data: ${userDoc.data()}');
        return role;
      }

      print('❌ DEBUG: User document does not exist in Firestore!');
      return 'user';
    } catch (e) {
      print('❌ ERROR getting user role: $e');
      return 'user';
    }
  }

  Future<Map<String, dynamic>?> getUserData() async {
    try {
      if (currentUser == null) return null;

      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(currentUser!.uid)
          .get();

      if (userDoc.exists) {
        return userDoc.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }

  Future<int> getUserPoints() async {
    try {
      if (currentUser == null) return 0;

      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(currentUser!.uid)
          .get();

      if (userDoc.exists) {
        return userDoc.get('points') ?? 0;
      }
      return 0;
    } catch (e) {
      print('Error getting user points: $e');
      return 0;
    }
  }

  Stream<DocumentSnapshot> getUserStream() {
    if (currentUser == null) {
      return Stream.empty();
    }
    return _firestore.collection('users').doc(currentUser!.uid).snapshots();
  }

  bool get isLoggedIn => currentUser != null;

  String? get userEmail => currentUser?.email;

  String? get userId => currentUser?.uid;
}