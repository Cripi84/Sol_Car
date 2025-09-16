import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sol_car/controller/firebase_auth_services.dart';
import 'package:sol_car/model/user.dart';
import 'package:sol_car/view/Home_Admin/home_admin.dart';
import 'package:sol_car/view/Home_Boss/home_boss.dart';
import 'package:sol_car/view/Home_Client/home_client.dart';
import 'package:sol_car/view/sign_up.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  /*Initialize Services*/
  final FirebaseAuthService _auth = FirebaseAuthService();
  /*Shared Preference (Save Crendentials)*/
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  /*Initialize Converter*/
  final FirebaseUserConverter converter = FirebaseUserConverter();
  /*Variables*/
  final _formkey = GlobalKey<FormState>();
  final TextEditingController emailAdress = TextEditingController();
  final TextEditingController password = TextEditingController();
  bool showPassword = true;
  bool loading = true;

  Future<void> _signIn(emailAdress, password) async {
    User? user = await _auth.signInWithEmailAndPassword(emailAdress, password);
    if (user != null) {
      /*Obtain the User Rol*/
      UserData actualUser = await converter.userRef
          .doc(user.uid)
          .get()
          .then((snapshot) => snapshot.data()!);
      final SharedPreferences prefs = await _prefs;
      /*Set News values in case of Change*/
      if (prefs.getString("emailAdress") != emailAdress ||
          prefs.getString("password") != password) {
        prefs.setString("emailAdress", emailAdress);
        prefs.setString("password", password);
      }
      if (actualUser.userRol == "Client") {
        /*Client Home Page*/
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomeClient()),
          (Route<dynamic> route) => false,
        );
      } else if (actualUser.userRol == "Jefe") {
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomeBoss()),
          (Route<dynamic> route) => false,
        );
      } else {
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomeAdmin()),
          (Route<dynamic> route) => false,
        );
      }
    }
  }

  void _getCredentials() async {
    /*Local Variables */
    final SharedPreferences prefs = await _prefs;
    String? emailSH = prefs.getString("emailAdress");
    String? passwordSH = prefs.getString("password");
    if (emailSH != null && passwordSH != null) {
      _signIn(emailSH, passwordSH);
    } else {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _getCredentials();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFededeb),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: loading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : Center(
                child: Container(
                  height: MediaQuery.of(context).size.height / 1.9,
                  width: MediaQuery.of(context).size.width,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10)),
                  child: Center(
                    child: SingleChildScrollView(
                      child: Form(
                        key: _formkey,
                        child: Column(
                          children: [
                            const Text(
                              "SOL & CAR",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 20),
                            ),
                            const Image(
                              image: AssetImage("images/Logo_SC.webp"),
                              width: 120,
                              alignment: Alignment.center,
                            ),
                            TextFormField(
                              controller: emailAdress,
                              decoration: const InputDecoration(
                                  hintText: "Email",
                                  border: OutlineInputBorder()),
                              validator: (value) {
                                final RegExp emailRegex = RegExp(
                                  r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$',
                                );

                                if (value!.isEmpty) {
                                  return "¡Ingresar una dirrecion de Email!";
                                } else if (!emailRegex.hasMatch(value)) {
                                  return "¡El  Email no es valido!";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            TextFormField(
                              controller: password,
                              obscureText: showPassword,
                              decoration: InputDecoration(
                                  hintText: "Password",
                                  border: const OutlineInputBorder(),
                                  suffixIcon: IconButton(
                                      onPressed: () {
                                        setState(() {
                                          showPassword = !showPassword;
                                        });
                                      },
                                      icon: const Icon(Icons.remove_red_eye))),
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return "¡Ingresar una contraseña!";
                                } else if (value.length < 8) {
                                  return "¡Caracteres minimos: 8!";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            GestureDetector(
                              onTap: () async {
                                if (_formkey.currentState!.validate()) {
                                  _signIn(emailAdress.text, password.text);
                                }
                              },
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                width: MediaQuery.of(context).size.width,
                                decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.circular(10)),
                                child: const Text(
                                  "LOGIN",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text("¿No tienes una cuenta?",
                                    style: TextStyle(fontSize: 17)),
                                const SizedBox(
                                  width: 10,
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const SignUp(),
                                        ));
                                  },
                                  child: const Text(
                                    "¡Crea una!",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17),
                                  ),
                                )
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
