import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sol_car/common_toast_widgets/common.dart';
import 'package:sol_car/controller/firebase_auth_services.dart';
import 'package:sol_car/model/user.dart';
import 'package:sol_car/view/sign_in.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  /*Initialize Services*/
  final FirebaseAuthService _auth = FirebaseAuthService();
  /*Initialize Converter*/
  final FirebaseUserConverter converter = FirebaseUserConverter();
  /*Variables*/
  final _formkey = GlobalKey<FormState>();
  final TextEditingController name = TextEditingController();
  final TextEditingController lastName = TextEditingController();
  final TextEditingController identity = TextEditingController();
  final TextEditingController emailAdress = TextEditingController();
  final TextEditingController password = TextEditingController();
  bool showPassword = true;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _signUp() async {
    /*Verify User Authentification*/
    User? user = await _auth.signUpWithEmailAndPassword(
        emailAdress.text, password.text, identity.text);
    if (user != null) {
      await converter.userRef.doc(user.uid).set(UserData(
          name: name.text,
          lastName: lastName.text,
          identity: identity.text,
          emailAdress: emailAdress.text,
          userRol: "Client"));
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const SignIn()),
        (Route<dynamic> route) => false,
      );
      showToastMessage("¡Cuenta Creada!");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFededeb),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Center(
            child: Container(
          height: MediaQuery.of(context).size.height / 1.5,
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(10)),
          child: Center(
            child: SingleChildScrollView(
              child: Form(
                key: _formkey,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: const Icon(Icons.arrow_back_ios)),
                        const Expanded(
                          child: Text(
                            "Crear Usuario",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 20),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    TextFormField(
                      controller: name,
                      decoration: const InputDecoration(
                          hintText: "Nombre", border: OutlineInputBorder()),
                      validator: (value) {
                        if (value!.isEmpty) {
                          return "¡Ingresar un Nombre";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    TextFormField(
                      controller: lastName,
                      decoration: const InputDecoration(
                          hintText: "Apellido", border: OutlineInputBorder()),
                      validator: (value) {
                        if (value!.isEmpty) {
                          return "¡Ingresar un Apellido";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    TextFormField(
                      controller: identity,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          hintText: "Identidad", border: OutlineInputBorder()),
                      validator: (value) {
                        final RegExp identityRegex = RegExp(r'^\d+$');

                        if (value!.isEmpty) {
                          return "¡Ingresar un numero de identidad";
                        } else if (!identityRegex.hasMatch(value) ||
                            value.length < 13 ||
                            value.length > 13) {
                          return "¡El numero de identidad no es valido!";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    TextFormField(
                      controller: emailAdress,
                      decoration: const InputDecoration(
                          hintText: "Email", border: OutlineInputBorder()),
                      validator: (value) {
                        final RegExp emailRegex = RegExp(
                          r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$',
                        );

                        if (value!.isEmpty) {
                          return "¡Ingresar una dirrecion de Email!";
                        } else if (!emailRegex.hasMatch(value)) {
                          return "¡El Email no es valido!";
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
                        final RegExp passwordRegex = RegExp(
                            r'^(?=.*[A-Z])(?=.*\d)[A-Za-z\d@$!%*?&]{8,}$');
                        if (value!.isEmpty) {
                          return "¡Ingresar una contraseña!";
                        } else if (!passwordRegex.hasMatch(value)) {
                          return "Debe contener al menos:\n- Mayusculas\n- Un Digito\n- 8 caracteres minimo";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    GestureDetector(
                      onTap: () {
                        if (_formkey.currentState!.validate()) {
                          _signUp();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(10)),
                        child: const Text(
                          "CREATE ACCOUNT",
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
                  ],
                ),
              ),
            ),
          ),
        )),
      ),
    );
  }
}
