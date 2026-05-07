// In e:\life_copilot\frontend_flutter\lib\auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
// No longer need 'package:google_sign_in/google_sign_in.dart'

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  // Sign in with Email and Password
  Future<UserCredential?> signInWithEmailPassword(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw Exception('No user found for that email.');
      } else if (e.code == 'wrong-password') {
        throw Exception('Wrong password provided for that user.');
      } else {
        throw Exception('An error occurred: ${e.message}');
      }
    }
  }

  // Sign up with Email and Password
  Future<UserCredential?> signUpWithEmailPassword(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        throw Exception('The password provided is too weak.');
      } else if (e.code == 'email-already-in-use') {
        throw Exception('An account already exists for that email.');
      } else {
        throw Exception('An error occurred: ${e.message}');
      }
    }
  }

  // The signInWithGoogle method has been removed.

  // Simplified sign out method
  Future<void> signOut() async {
    try {
      // Only need to sign out from Firebase Auth now
      await _auth.signOut();
    } catch (e) {
      print("Error during sign out: $e");
    }
  }
}