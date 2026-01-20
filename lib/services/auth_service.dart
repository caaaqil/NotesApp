import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // SIGN UP
  Future<String?> signUp(String email, String password, String name) async {
    try {
      UserCredential userCred =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      String uid = userCred.user!.uid;

      await _db.collection('users').doc(uid).set({
        'name': name,
        'email': email,
        'createdAt': Timestamp.now(),
      });

      return null; // success
    } catch (e) {
      return e.toString();
    }
  }

  // SIGN IN + Firestore CHECK
  Future<String?> signIn(String email, String password) async {
    try {
      UserCredential userCred =
          await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      String uid = userCred.user!.uid;

      DocumentSnapshot userDoc =
          await _db.collection('users').doc(uid).get();

      if (!userDoc.exists) {
        await _auth.signOut();
        return "User not found in database";
      }

      return null; // success
    } catch (e) {
      return e.toString();
    }
  }

  void signOut() {
    _auth.signOut();
  }
}
