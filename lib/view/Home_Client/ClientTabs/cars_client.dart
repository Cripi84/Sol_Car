import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:sol_car/model/car.dart';

class CarsClient extends StatefulWidget {
  const CarsClient({super.key, required this.clientIdentity});
  final String clientIdentity;

  @override
  State<CarsClient> createState() => _CarsClientState();
}

class _CarsClientState extends State<CarsClient> {
  /*Initialize Converter*/
  final FirebaseCarConverter converter = FirebaseCarConverter();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot<CarData>>(
          stream: converter.getCarsByIdentity(widget.clientIdentity),
          builder: (BuildContext context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Something went wrong'));
            } else if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            List<CarData> carsList =
                snapshot.data!.docs.map((doc) => doc.data()).toList();
            return carsList.isEmpty
                ? const Center(
                    child: Text("¡No tienes Autos en el taller!"),
                  )
                : ListView.builder(
                    itemCount: carsList.length,
                    itemBuilder: (context, index) {
                      CarData actualCar = carsList[index];
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: ListTile(
                          title: Row(
                            children: [
                              CircleAvatar(
                                radius: 40,
                                foregroundImage: NetworkImage(actualCar.url),
                              ),
                              const SizedBox(
                                width: 20,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    actualCar.model.toUpperCase(),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Text(actualCar.plate)
                                ],
                              )
                            ],
                          ),
                          trailing: IconButton(
                              onPressed: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          CarStation(uid: actualCar.uid),
                                    ));
                              },
                              icon: const Icon(Icons.directions_car)),
                        ),
                      );
                    },
                  );
          }),
    );
  }
}

/*Car State*/
class CarStation extends StatefulWidget {
  const CarStation({super.key, required this.uid});
  final String uid;
  @override
  State<CarStation> createState() => _CarStationState();
}

class _CarStationState extends State<CarStation> {
  /*Initialize Converter*/
  final FirebaseCarConverter converter = FirebaseCarConverter();
  /*Get UID Instance*/
  late Stream<DocumentSnapshot<CarData>> documentStream;

  @override
  void initState() {
    super.initState();
    documentStream = converter.carRef.doc(widget.uid).snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Proceso del Vehiculo"),
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot<CarData>>(
        stream: documentStream,
        builder: (BuildContext context,
            AsyncSnapshot<DocumentSnapshot<CarData>> snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong'));
          } else if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          CarData? car = snapshot.data!.data();
          return car != null
              ? Column(
                  children: [
                    _getTile("Recepcion", "Vehiculo Recibido"),
                    _getTile("Diagnostico", car.diagnostic),
                    _getTile("Presupuesto",
                        car.billing.isNotEmpty ? "Lps.${car.billing}" : ""),
                    _getTile(
                        "Asignacion",
                        car.technician.isEmpty
                            ? ""
                            : "Se asigno un tecnico a su vehiculo"),
                    _getTile("Facturacion",car.payment),
                    _getTile("Orden Finalizada", car.finalOrder?"¡Ya puede retirar su vehiculo!":""),
                  ],
                )
              : const Center(
                  child: Text("¡Registro Eliminado!",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                );
        },
      ),
    );
  }

  Widget _getTile(String title, String information) {
    return ListTile(
        title: Text(title),
        trailing: IconButton(
            onPressed: () {
              if (information.isNotEmpty) {
                _showDialog(context, title, information);
              } else {
                _showDialog(context, "Estado", "$title en proceso");
              }
            },
            icon: Icon(
              information.isEmpty ? Icons.hourglass_empty : Icons.check,
              color: information.isEmpty ? Colors.orange : Colors.green,
            )));
  }

  void _showDialog(BuildContext context, String title, String information) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            textAlign: TextAlign.center,
          ),
          content: Text(information, textAlign: TextAlign.justify,),
          actions: [
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
