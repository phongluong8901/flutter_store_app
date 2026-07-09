import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class VendorAuthController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> registerNewUser(
    String email,
    String fullName,
    String password,
  ) async {
    String res = 'Có lỗi xảy ra';
    try {
      if (email.isNotEmpty && fullName.isNotEmpty && password.isNotEmpty) {
        UserCredential userCredential = await _auth
            .createUserWithEmailAndPassword(email: email, password: password);

        // Kiểm tra user an toàn
        User? user = userCredential.user;

        if (user != null) {
          await _firestore.collection('vendors').doc(user.uid).set({
            'fullName': fullName,
            'storeImage': "",
            'email': email,
            'uid': user.uid,
            'pinCode': "",
            'locality': "",
            'city': "",
            'state': "",
          });
          res = 'success';
        } else {
          res = 'Cannot create user. Please try again.';
        }
      } else {
        res = 'fill all things, please';
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        res = 'The password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        res = 'The account already exists for that email.';
      } else {
        res = e.message ?? 'Something went wrong';
      }
    } catch (e) {
      res = e.toString();
    }
    return res;
  }

  /// Login User
  Future<String> loginUser(String email, String password) async {
    String res = 'something went wrong';

    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      res = 'success';
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        res = 'No user found for that email.';
      } else if (e.code == 'wrong-password') {
        res = 'Wrong password provided for the taht user.';
      }
    }

    return res;
  }
}
