import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:sol_car/model/user.dart';

class ClientsAdmin extends StatefulWidget {
  const ClientsAdmin({super.key});

  @override
  State<ClientsAdmin> createState() => _ClientsAdminState();
}

class _ClientsAdminState extends State<ClientsAdmin> {
  /*Initialize Converter*/
  final FirebaseUserConverter converter = FirebaseUserConverter();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot<UserData>>(
          stream: converter.getClients("Client"),
          builder: (BuildContext context,
              AsyncSnapshot<QuerySnapshot<UserData>> snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Something went wrong'));
            } else if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            List<UserData> clientList =
                snapshot.data!.docs.map((doc) => doc.data()).toList();
            return clientList.isEmpty
                ? const Center(
                    child: Text(
                    "¡No hay clientes!",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ))
                : ListView.builder(
                    itemCount: clientList.length,
                    itemBuilder: (context, index) {
                      UserData client = clientList[index];
                      return ListTile(
                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${client.name} ${client.lastName}",
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(client.identity)
                          ],
                        ),
                      );
                    },
                  );
          }),
    );
  }
}
