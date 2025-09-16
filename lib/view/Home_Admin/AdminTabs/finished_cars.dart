import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:sol_car/model/car.dart';
import 'package:sol_car/model/user.dart';
import 'package:sol_car/view/Home_Boss/car_profile.dart';

class FinishedCars extends StatefulWidget {
  const FinishedCars({super.key});

  @override
  State<FinishedCars> createState() => _FinishedCarsState();
}

class _FinishedCarsState extends State<FinishedCars> {
  /*Initialize Converter*/
  final FirebaseCarConverter converter = FirebaseCarConverter();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: StreamBuilder<QuerySnapshot<CarData>>(
            stream: converter.carRegRef.snapshots(),
            builder: (BuildContext context,
                AsyncSnapshot<QuerySnapshot<CarData>> snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text('Something went wrong'));
              } else if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              List<CarData> carsFinished =
                  snapshot.data!.docs.map((doc) => doc.data()).toList();
              return carsFinished.isEmpty
                  ? const Center(
                      child: Text(
                      "¡No hay Vehiculos Finalizados!",
                    ))
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: carsFinished.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemBuilder: (context, index) {
                        CarData car = carsFinished[index];
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CarProfile(
                                    uid: car.uid,
                                    plate: car.plate,
                                    finish: true,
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
            }));
  }
}
