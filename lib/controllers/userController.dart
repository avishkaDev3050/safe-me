import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:my_dairy/models/user-models.dart';

class AuthController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ================= REGISTER =================
  Future<void> registerUser(UserModel user) async {
    try {
      // 1️⃣ Create user in Firebase Auth
      UserCredential credential =
          await _auth.createUserWithEmailAndPassword(
        email: user.email,
        password: user.password,
      );

      final String uid = credential.user!.uid;

      // 2️⃣ Save user in Firestore
      await _firestore.collection('users').doc(uid).set({
        'name': user.name,
        'email': user.email,
        'uid': uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    } catch (e) {
      throw Exception("Something went wrong. Try again.");
    }
  }

  // ================= LOGIN =================
  Future<void> loginUser(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  // ================= LOGOUT =================
  Future<void> logout() async {
    await _auth.signOut();
  }

  // ================= CURRENT USER =================
  User? get currentUser => _auth.currentUser;

  // ================= ERROR HANDLER =================
  Exception _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return Exception("Email already in use");
      case 'invalid-email':
        return Exception("Invalid email address");
      case 'weak-password':
        return Exception("Password is too weak");
      case 'user-not-found':
        return Exception("User not found");
      case 'wrong-password':
        return Exception("Wrong password");
      default:
        return Exception(e.message ?? "Authentication error");
    }
  }
}
