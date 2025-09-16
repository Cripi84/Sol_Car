import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sol_car/common_toast_widgets/common.dart';
import 'package:sol_car/model/user.dart';


class FirebaseAuthService {
  /*Initialize Auth Services*/
  final FirebaseAuth _auth = FirebaseAuth.instance;
  /*Initialize Converter*/
  final FirebaseUserConverter converter = FirebaseUserConverter();
  
  
  /*Create User*/
  Future<User?> signUpWithEmailAndPassword(
      String emailAdress, String password, String identity) async {
    try {
      /*Validate Identity*/
      QuerySnapshot<UserData> snapshot =
          await converter.userRef.where("identity", isEqualTo: identity).get();
      if (snapshot.docs.isEmpty) {
        UserCredential credential = await _auth.createUserWithEmailAndPassword(
            email: emailAdress, password: password);
        return credential.user;
      }
      showToastMessage("¡Numero de Identidad Existente!");
  

    } on FirebaseAuthException catch (e) {
      if (e.code == "email-already-in-use") {
        showToastMessage("¡Email Existente!");
      } else {
        showToastMessage(e.code);
      }
    }
    return null;
  }
  

  /*SignIn User*/
  Future<User?> signInWithEmailAndPassword(
      String emailAdress, String password) async {
    try {
      UserCredential credential = await _auth.signInWithEmailAndPassword(
          email: emailAdress, password: password);
      return credential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == "invalid-credential" || e.code == "wrong-password") {
        showToastMessage("Crendenciales Invalidas");
      }else{
        showToastMessage(e.code);
      }
    }
    return null;
  }
}
