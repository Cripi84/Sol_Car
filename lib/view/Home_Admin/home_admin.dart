import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sol_car/common_toast_widgets/common.dart';
import 'package:sol_car/controller/firebase_auth_services.dart';
import 'package:sol_car/model/technician.dart';
import 'package:sol_car/model/user.dart';
import 'package:sol_car/view/Home_Admin/AdminTabs/bosses_admin.dart';
import 'package:sol_car/view/Home_Admin/AdminTabs/clients.dart';
import 'package:sol_car/view/Home_Admin/AdminTabs/finished_cars.dart';
import 'package:sol_car/view/Home_Admin/AdminTabs/products_admin.dart';
import 'package:sol_car/view/Home_Admin/AdminTabs/technicians_admin.dart';
import 'package:sol_car/view/sign_in.dart';

class HomeAdmin extends StatefulWidget {
  const HomeAdmin({super.key});

  @override
  State<HomeAdmin> createState() => _HomeAdminState();
}

class _HomeAdminState extends State<HomeAdmin> {
  /*Initialize Services*/
  final FirebaseAuthService _auth = FirebaseAuthService();
  /*Shared Preference (Save Crendentials)*/
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  /*Initialize Converter*/
  final FirebaseUserConverter converter = FirebaseUserConverter();
  final FirebaseTechnicianConverter converterTech =
      FirebaseTechnicianConverter();

  /*Variables*/
  final formkey = GlobalKey<FormState>();
  final TextEditingController name = TextEditingController();
  final TextEditingController lastName = TextEditingController();
  final TextEditingController identity = TextEditingController();
  final TextEditingController emailAdress = TextEditingController();
  final TextEditingController password = TextEditingController();
  int _selectedIndex = 0;
  bool showPassword = true;

  List<Widget> tabs = [
    const ClientsAdmin(),
    const BossesAdmin(),
    const TechAdmin(),
    const FinishedCars(),
    const ProductsAdmin()
  ];

  void clearElements() {
    name.clear();
    lastName.clear();
    identity.clear();
    emailAdress.clear();
    password.clear();
  }

  Future<void> _createTechnicianFB() async {
    //Reference
    DocumentReference docRef =
        FirebaseFirestore.instance.collection('technician').doc();
    await converterTech.techRef
        .doc(docRef.id)
        .set(TechnicianData(name: name.text, uid: docRef.id));
    if (!mounted) return;
    Navigator.pop(context, true);
    name.clear();
    showToastMessage("Tecnico Creado!");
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
          userRol: "Jefe"));
      if (!mounted) return;
      Navigator.pop(context, true);
      clearElements();
      showToastMessage("Jefe Creado!");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: tabs[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Clientes"),
          BottomNavigationBarItem(
              icon: Icon(Icons.accessibility), label: "Jefes"),
          BottomNavigationBarItem(icon: Icon(Icons.build), label: "Tecnicos"),
          BottomNavigationBarItem(
              icon: Icon(Icons.car_repair), label: "Vehiculos Finalizados"),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag), label: "Productos"),
        ],
      ),
      floatingActionButton: speedButton(),
      drawer: myDrawer(),
    );
  }

  Future<void> _createTechnician() {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
            title: const Text(
              "Crear Tecnico",
              textAlign: TextAlign.center,
            ),
            content: SizedBox(
              width: MediaQuery.sizeOf(context).width,
              height: 140,
              child: Form(
                  key: formkey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextFormField(
                        controller: name,
                        decoration: const InputDecoration(
                            hintText: "Nombre del Tecnico"),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return "Ingrese un nombre";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      GestureDetector(
                        onTap: () {
                          if (formkey.currentState!.validate()) {
                            _createTechnicianFB();
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(10)),
                          child: const Text(
                            "CREATE TECHNICIAN",
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 20),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  )),
            ));
      },
    );
  }

  Future<void> _createBoss() {
    return showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text(
                "Crear Jefe de Pista",
                textAlign: TextAlign.center,
              ),
              content: SizedBox(
                width: MediaQuery.sizeOf(context).width,
                child: SingleChildScrollView(
                  child: Form(
                      key: formkey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: name,
                            decoration: const InputDecoration(
                                hintText: "Nombre",
                                border: OutlineInputBorder()),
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
                                hintText: "Apellido",
                                border: OutlineInputBorder()),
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
                                hintText: "Identidad",
                                border: OutlineInputBorder()),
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
                                hintText: "Email",
                                border: OutlineInputBorder()),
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
                          const SizedBox(height: 10),
                          GestureDetector(
                            onTap: () {
                              if (formkey.currentState!.validate()) {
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
                        ],
                      )),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget speedButton() {
    return SpeedDial(
      icon: Icons.add,
      activeIcon: Icons.close,
      spaceBetweenChildren: 4,
      children: [
        SpeedDialChild(
            onTap: () => _createBoss(),
            child: const Icon(Icons.accessibility),
            labelWidget: Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Material(
                elevation: 8.0,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                    width: 150,
                    height: 30,
                    decoration: const BoxDecoration(),
                    child: const Center(
                      child: Text("Agregar Jefe"),
                    )),
              ),
            )),
        SpeedDialChild(
            onTap: () => _createTechnician(),
            child: const Icon(Icons.build),
            labelWidget: Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Material(
                elevation: 8.0,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                    width: 150,
                    height: 30,
                    decoration: const BoxDecoration(),
                    child: const Center(
                      child: Text("Agregar Tecnico"),
                    )),
              ),
            )),
        SpeedDialChild(
            child: const Icon(Icons.shopping_bag),
            labelWidget: Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Material(
                elevation: 8.0,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                    width: 150,
                    height: 30,
                    decoration: const BoxDecoration(),
                    child: const Center(
                      child: Text("Agregar Producto"),
                    )),
              ),
            ))
      ],
    );
  }

  Widget myDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 230,
            child: DrawerHeader(
                child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  "images/Logo_SC.webp",
                  width: 120,
                ),
                const Text(
                  "SOL & CAR",
                  style: TextStyle(fontWeight: FontWeight.bold),
                )
              ],
            )),
          ),
          ListTile(
            leading: const Icon(Icons.arrow_back_ios),
            title: const Text("Agregar Jefe de Pista"),
            onTap: () {
              Navigator.pop(context);
              _createBoss();
            },
          ),
          ListTile(
            leading: const Icon(Icons.arrow_back_ios),
            title: const Text("Agregar Tecnico"),
            onTap: () {
              Navigator.pop(context);
              _createTechnician();
            },
          ),
          ListTile(
            leading: const Icon(Icons.arrow_back_ios),
            title: const Text("Agregar Producto"),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.arrow_back_ios),
            title: const Text("Cerrar Sesion"),
            onTap: () async {
              /*Delete Saved Credentials*/
              final SharedPreferences prefs = await _prefs;
              prefs.remove("emailAdress");
              prefs.remove("Password");
              /*SignOut current Firebase Instance*/
              await FirebaseAuth.instance.signOut();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const SignIn()),
                (Route<dynamic> route) => false,
              );
            },
          )
        ],
      ),
    );
  }
}
