import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sol_car/model/car.dart';
import 'package:sol_car/view/Home_Boss/car_profile.dart';
import 'package:sol_car/view/Home_Boss/create_edit.dart';
import 'package:sol_car/view/sign_in.dart';

class HomeBoss extends StatefulWidget {
  const HomeBoss({super.key});

  @override
  State<HomeBoss> createState() => _HomeBossState();
}

class _HomeBossState extends State<HomeBoss> {
  /*Shared Preference (Save Crendentials)*/
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  /*Initialize Converter*/
  final FirebaseCarConverter converter = FirebaseCarConverter();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("VEHICULOS"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot<CarData>>(
          stream: converter.carRef.snapshots(),
          builder: (BuildContext context,
              AsyncSnapshot<QuerySnapshot<CarData>> snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Something went wrong'));
            } else if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            List<CarData> carsList =
                snapshot.data!.docs.map((doc) => doc.data()).toList();
            return carsList.isEmpty
                ? const Center(
                    child: Text(
                    "¡No hay registros!",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ))
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: carsList.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemBuilder: (context, index) {
                      CarData car = carsList[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CarProfile(
                                  uid: car.uid,
                                  plate: car.plate,
                                ),
                              ));
                        },
                        child: Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.grey[300]),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                car.plate,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              Text(car.clientName)
                            ],
                          ),
                        ),
                      );
                    },
                  );
          }),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const CreateEdit(edit: false)));
        },
        child: const Icon(Icons.add),
      ),
      drawer: myDrawer(),
    );
  }

  /*Widgets*/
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
