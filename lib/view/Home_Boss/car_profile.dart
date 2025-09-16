import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:sol_car/common_toast_widgets/common.dart';
import 'package:sol_car/model/car.dart';
import 'package:sol_car/model/technician.dart';
import 'package:sol_car/view/Home_Boss/create_edit.dart';
import 'package:url_launcher/url_launcher_string.dart';

class CarProfile extends StatefulWidget {
  const CarProfile(
      {super.key, required this.uid, required this.plate, this.finish});
  final String uid;
  final String plate;
  final bool? finish;
  @override
  State<CarProfile> createState() => _CarProfileState();
}

class _CarProfileState extends State<CarProfile> {
  /*Initialize Converter*/
  final FirebaseCarConverter converter = FirebaseCarConverter();
  final FirebaseTechnicianConverter converterTech =
      FirebaseTechnicianConverter();
  /*Get UID Instance*/
  late Stream<DocumentSnapshot<CarData>> documentStream;
  List<String> technicianNames = [];

  @override
  void initState() {
    super.initState();
    if (widget.finish != null) {
      documentStream = converter.carRegRef.doc(widget.uid).snapshots();
    } else {
      documentStream = converter.carRef.doc(widget.uid).snapshots();
    }
  }

  Future<void> _deleteCar() async {
    /*Delete Car UID */
    if (!mounted) return;
    Navigator.pop(context);
    Navigator.pop(context);
    await converter.carRef.doc(widget.uid).delete();
    showToastMessage("¡Registro Eliminado!");
  }

  Future<void> _retireCar(CarData car) async {
    /*Delete Car UID */
    if (!mounted) return;
    Navigator.pop(context);
    Navigator.pop(context);
    await converter.carRef.doc(widget.uid).delete();
    //Add to new Table
    DocumentReference docRef =
        FirebaseFirestore.instance.collection('carsRegister').doc();
    car.uid = docRef.id;
    await converter.carRegRef.doc(docRef.id).set(car);
    showToastMessage("¡Registro Finalizado!");
  }

  Future<void> _showTechnician(String userPhone) async {
    String? dropdownValue;
    return showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text(
                "Asignar Tecnico",
                textAlign: TextAlign.center,
              ),
              content: SizedBox(
                  width: MediaQuery.sizeOf(context).width,
                  height: 50,
                  child: StreamBuilder<QuerySnapshot<TechnicianData>>(
                      stream: converterTech.techRef.snapshots(),
                      builder: (BuildContext context,
                          AsyncSnapshot<QuerySnapshot<TechnicianData>>
                              snapshot) {
                        if (snapshot.hasError) {
                          return const Center(
                              child: Text('Something went wrong'));
                        } else if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }

                        List<TechnicianData> techList = snapshot.data!.docs
                            .map((doc) => doc.data())
                            .toList();
                        // Map Values to String List
                        technicianNames = techList
                            .map((technician) => technician.name)
                            .toList();

                        if (technicianNames.isNotEmpty &&
                            dropdownValue == null) {
                          dropdownValue = technicianNames.first;
                        }
                        return technicianNames.isEmpty
                            ? const Text("No hay Tecnicos Disponibles")
                            : Column(
                                children: [
                                  DropdownButton<String>(
                                    isExpanded: true,
                                    value: dropdownValue,
                                    icon: const Icon(Icons.arrow_downward),
                                    elevation: 16,
                                    style: const TextStyle(
                                        color: Colors.deepPurple),
                                    underline: Container(
                                      height: 2,
                                      color: Colors.deepPurpleAccent,
                                    ),
                                    onChanged: (String? value) {
                                      // This is called when the user selects an item.
                                      setState(() {
                                        dropdownValue = value!;
                                      });
                                    },
                                    items: technicianNames
                                        .map<DropdownMenuItem<String>>(
                                            (String value) {
                                      return DropdownMenuItem<String>(
                                        value: value,
                                        child: Text(value),
                                      );
                                    }).toList(),
                                  )
                                ],
                              );
                      })),
              actions: <Widget>[
                technicianNames.isNotEmpty
                    ? TextButton(
                        onPressed: () =>
                            _saveTechnician(dropdownValue!, userPhone),
                        child: const Text("Guardar"))
                    : Container(),
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Cancelar"))
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _orderDialog(String model, String plate, String userPhone) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            "¿Deseas Finalizar la orden?",
            textAlign: TextAlign.center,
          ),
          actions: <Widget>[
            TextButton(
                onPressed: () => _sentOrder(model, plate, userPhone),
                child: const Text("Aceptar")),
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancelar"))
          ],
        );
      },
    );
  }

  Future<void> paymentDialog(String model, String plate, String userPhone) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            "¿Enviar Facturizacion al cliente?",
            textAlign: TextAlign.center,
          ),
          actions: <Widget>[
            TextButton(
                onPressed: () => _sendPayment(model, plate, userPhone),
                child: const Text("Aceptar")),
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancelar"))
          ],
        );
      },
    );
  }

  Future<void> _retireDialog(CarData car) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            "¿El vehiculo a sido retirado?",
            textAlign: TextAlign.center,
          ),
          actions: <Widget>[
            TextButton(
                onPressed: () => _retireCar(car), child: const Text("Aceptar")),
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancelar"))
          ],
        );
      },
    );
  }

  Future<void> _deleteDialog() {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            "¿Seguro que deseas elimnar este registro?",
            textAlign: TextAlign.center,
          ),
          actions: <Widget>[
            TextButton(
                onPressed: () => _deleteCar(), child: const Text("Aceptar")),
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancelar"))
          ],
        );
      },
    );
  }

  Future<void> _saveTechnician(String technician, userPhone) async {
    String defaultPayment =
        "Estimado Cliente/a se ha asignado un tecnico para trabajar en su vehiculo.";
    //URL
    String url = 'https://wa.me/504$userPhone?text=$defaultPayment';
    try {
      await converter.carRef.doc(widget.uid).update({'technician': technician});
      if (!mounted) return;
      Navigator.pop(context);
      showToastMessage("Tecnico Asignado!");
      launchUrlString(url);
    } catch (e) {
      showToastMessage("Error al asignar el Tecnico: $e");
    }
  }

  Future<void> _sendPayment(
      String model, String placa, String userPhone) async {
    String defaultPayment =
        "Estimado Cliente/a le informamos que para continuar con el proceso de su vehiculo $model-$placa ya puede acudir a caja para realizar su pago.";
    //URL
    String url = 'https://wa.me/504$userPhone?text=$defaultPayment';
    try {
      await converter.carRef
          .doc(widget.uid)
          .update({'payment': defaultPayment});
      if (!mounted) return;
      Navigator.pop(context);
      //Open Whatsapp
      await launchUrlString(url);
    } catch (e) {
      showToastMessage("Error al asignar el Tecnico: $e");
    }
  }

  Future<void> _sentOrder(String model, String placa, String userPhone) async {
    String defaultPayment =
        "Estimado Cliente/a le informamos que su vehiculo $model-$placa ya se encuentra finalizado. Acuda a nuestras instalaciones para hacer retiro del vehiculo.";
    //URL
    String url = 'https://wa.me/504$userPhone?text=$defaultPayment';
    try {
      await converter.carRef.doc(widget.uid).update({'finalOrder': true});
      if (!mounted) return;
      Navigator.pop(context);
      //Open Whatsapp
      await launchUrlString(url);
    } catch (e) {
      showToastMessage("Error al asignar el Tecnico: $e");
    }
  }

  Future<void> _saveDiagnostic(String diagnostico) async {
    try {
      await converter.carRef
          .doc(widget.uid)
          .update({'diagnostic': diagnostico});
      if (!mounted) return;
      Navigator.pop(context);
      showToastMessage("¡Diagnóstico guardado!");
    } catch (e) {
      showToastMessage("Error al guardar el diagnóstico: $e");
    }
  }

  Future<void> _diagnosticDialog(BuildContext context) {
    final TextEditingController diagnostic = TextEditingController();
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Diagnóstico del carro'),
          content: SizedBox(
            width: MediaQuery.of(context).size.width,
            child: TextField(
              controller: diagnostic,
              decoration: const InputDecoration(
                  hintText: 'Escribe el diagnóstico aquí...'),
              maxLines: null,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _saveDiagnostic(diagnostic.text);
              },
              child: const Text('Guardar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancelar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveBilling(String billing) async {
    try {
      await converter.carRef.doc(widget.uid).update({'billing': billing});
      if (!mounted) return;
      Navigator.pop(context);
      showToastMessage("Presupuesto guardado!");
    } catch (e) {
      showToastMessage("Error al guardar el presupuesto: $e");
    }
  }

  Future<void> _billingDialog(BuildContext context) {
    final TextEditingController billing = TextEditingController();
    final formkey = GlobalKey<FormState>();

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Presupuesto"),
          content: Form(
            key: formkey,
            child: TextFormField(
              controller: billing,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(hintText: "Ingrese el prespuesto Lps."),
              validator: (value) {
                RegExp doubleREG = RegExp(r'^\d+(\.\d+)?$');
                if (value!.isEmpty) {
                  return "¡Ingrese un monto!";
                } else if (!doubleREG.hasMatch(value)) {
                  return "¡Monto Invalido!";
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (formkey.currentState!.validate()) {
                  _saveBilling(billing.text);
                }
              },
              child: const Text('Guardar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancelar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(widget.plate),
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
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 60,
                            backgroundImage: NetworkImage(car.url),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            "Informacion del Cliente",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 5),
                          getInfo("Nombre del Cliente", car.clientName),
                          const SizedBox(height: 5),
                          getInfo("Numero de Identidad", car.clientIdentity),
                          const SizedBox(height: 5),
                          getInfo("Numero de Telefono", car.clientCellphone),
                          const SizedBox(height: 10),
                          const Text(
                            "Informacion del Vehiculo",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 5),
                          getInfo("Numero de Placa", car.plate),
                          const SizedBox(height: 5),
                          getInfo("Marca", car.label),
                          const SizedBox(height: 5),
                          getInfo("Modelo", car.model),
                          const SizedBox(height: 5),
                          getInfo("Año", car.year),
                          const SizedBox(height: 5),
                          getInfo("Color", car.color),
                          const SizedBox(height: 10),
                          const Text(
                            "Procesos Realizados",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 5),
                          getInfo("Diagnostico", car.diagnostic),
                          getInfo("Presupuesto", "Lps.${car.billing}"),
                          getInfo("Tecnico", car.technician),
                          getInfo(
                              "Facturizacion",
                              car.payment.isNotEmpty
                                  ? "La notificacion a sido enviada."
                                  : ""),
                          const SizedBox(height: 10),
                          if (widget.finish == null)
                            const Text(
                              "Procesos",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15),
                              textAlign: TextAlign.center,
                            ),
                          if (widget.finish == null)
                            SizedBox(
                              height: 300,
                              child: GridView.count(
                                crossAxisCount: 2,
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.all(16),
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                children: [
                                  if (!car.finalOrder)
                                    GestureDetector(
                                      onTap: () {
                                        _diagnosticDialog(context);
                                      },
                                      child: Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: Colors.grey[300]),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.search),
                                              Text(
                                                car.diagnostic.isEmpty
                                                    ? "Diagnostico"
                                                    : " Editar Diagnostico",
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          )),
                                    ),
                                  if (!car.finalOrder)
                                    GestureDetector(
                                      onTap: () {
                                        if (car.diagnostic.isEmpty) {
                                          showDialog(
                                            context: context,
                                            builder: (context) =>
                                                const AlertDialog(
                                              title: Text(
                                                  "¡No se a ingresado un diagnostico!", textAlign: TextAlign.center,),
                                            ),
                                          );
                                        } else{
                                          _billingDialog(context);
                                        }
                                      },
                                      child: Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: Colors.grey[300]),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.money),
                                              Text(
                                                car.billing.isEmpty
                                                    ? "Presupuesto"
                                                    : " Editar Presupuesto",
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          )),
                                    ),
                                  if (!car.finalOrder)
                                    GestureDetector(
                                      onTap: () =>
                                          _showTechnician(car.clientCellphone),
                                      child: Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: Colors.grey[300]),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.build),
                                              Text(
                                                car.technician.isEmpty
                                                    ? "Tecnico"
                                                    : "Editar Tecnico",
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ],
                                          )),
                                    ),
                                  if (car.payment.isEmpty)
                                    GestureDetector(
                                      onTap: () {
                                        if (car.billing.isEmpty) {
                                          showDialog(
                                            context: context,
                                            builder: (context) =>
                                                const AlertDialog(
                                              title: Text(
                                                "¡No se a ingresado un presupuesto!",
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          );
                                        } else {
                                          paymentDialog(car.model, car.plate,
                                              car.clientCellphone);
                                        }
                                      },
                                      child: Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: Colors.grey[300]),
                                          child: const Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.receipt_long),
                                              Text(
                                                "Facturizacion",
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ],
                                          )),
                                    ),
                                  if (!car.finalOrder)
                                    GestureDetector(
                                      onTap: () {
                                        //Validate every campos
                                        if (car.diagnostic.isEmpty ||
                                            car.billing.isEmpty ||
                                            car.payment.isEmpty ||
                                            car.technician.isEmpty) {
                                          showDialog(
                                            context: context,
                                            builder: (context) =>
                                                const AlertDialog(
                                              title: Text(
                                                "¡Procesos Pendientes!",
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          );
                                        } else {
                                          _orderDialog(car.model, car.plate,
                                              car.clientCellphone);
                                        }
                                      },
                                      child: Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: Colors.grey[300]),
                                          child: const Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.check),
                                              Text(
                                                "Finalizacion",
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ],
                                          )),
                                    ),
                                  if (!car.finalOrder)
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => CreateEdit(
                                                edit: true,
                                                editCar: car,
                                              ),
                                            ));
                                      },
                                      child: Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: Colors.grey[300]),
                                          child: const Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.edit),
                                              Text(
                                                "Editar",
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ],
                                          )),
                                    ),
                                  if (!car.finalOrder)
                                    GestureDetector(
                                      onTap: () {
                                        _deleteDialog();
                                      },
                                      child: Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: Colors.grey[300]),
                                          child: const Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.close),
                                              Text(
                                                "Eliminar",
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ],
                                          )),
                                    ),
                                  if (car.finalOrder)
                                    GestureDetector(
                                      onTap: () => _retireDialog(car),
                                      child: Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: Colors.grey[300]),
                                          child: const Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.edit),
                                              Text(
                                                "Retiro del Vehiculo",
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ],
                                          )),
                                    ),
                                ],
                              ),
                            )
                        ],
                      ),
                    ),
                  )
                : const Center(
                    child: Text("¡Registro Eliminado!",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 20)),
                  );
          },
        ));
  }

  Widget getInfo(String title, String info) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$title:",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Flexible(
            child: Text(
          info,
          overflow: TextOverflow.clip,
          textAlign: TextAlign.justify,
        ))
      ],
    );
  }
}
