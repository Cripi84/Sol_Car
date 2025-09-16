import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sol_car/model/user.dart';
import 'package:sol_car/view/Home_Client/ClientTabs/cars_client.dart';
import 'package:sol_car/view/Home_Client/ClientTabs/products_client.dart';
import 'package:sol_car/view/Home_Client/ClientTabs/service_client.dart';
import 'package:sol_car/view/sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeClient extends StatefulWidget {
  const HomeClient({super.key});

  @override
  State<HomeClient> createState() => _HomeClientState();
}

class _HomeClientState extends State<HomeClient> {
  /*Initialize Converter*/
  final FirebaseUserConverter converter = FirebaseUserConverter();
  /*Shared Preference (Save Crendentials)*/
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  /*User Instance*/
  User? user = FirebaseAuth.instance.currentUser;
  late Stream<DocumentSnapshot<UserData>> documentStream;
  /*Variables*/
  int _selectedIndex = 0;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    documentStream = converter.userRef.doc(user!.uid).snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: StreamBuilder<DocumentSnapshot<UserData>>(
          stream: documentStream,
          builder: (BuildContext context,
              AsyncSnapshot<DocumentSnapshot<UserData>> snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Something went wrong'));
            } else if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            UserData? actualUser = snapshot.data!.data();
            List<Widget> children = [
              //Tabs
              CarsClient(clientIdentity: actualUser!.identity),
              const ServiceClient(),
              const ProductsClient(),
            ];
            return children[_selectedIndex];
          }),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.build), label: "Servicios"),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag), label: "Productos")
        ],
      ),
      drawer: myDrawer(),
    );
  }

  /*Widgets Called*/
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
