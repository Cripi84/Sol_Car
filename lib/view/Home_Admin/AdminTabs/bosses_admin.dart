import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:sol_car/model/user.dart';

class BossesAdmin extends StatefulWidget {
  const BossesAdmin({super.key});

  @override
  State<BossesAdmin> createState() => _BossesAdminState();
}

class _BossesAdminState extends State<BossesAdmin> {
  /*Initialize Converter*/
  final FirebaseUserConverter converter = FirebaseUserConverter();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot<UserData>>(
          stream: converter.getClients("Jefe"),
          builder: (BuildContext context,
              AsyncSnapshot<QuerySnapshot<UserData>> snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Something went wrong'));
            } else if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            List<UserData> bossesList =
                snapshot.data!.docs.map((doc) => doc.data()).toList();
            return bossesList.isEmpty
                ? const Center(
                    child: Text(
                    "¡No hay Jefes!",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ))
                : ListView.builder(
                    itemCount: bossesList.length,
                    itemBuilder: (context, index) {
                      UserData boss = bossesList[index];
                      return ListTile(
                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${boss.name} ${boss.lastName}",
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(boss.identity)
                          ],
                        ),                      
                      );
                    },
                  );
          }),
    );
  }
}
