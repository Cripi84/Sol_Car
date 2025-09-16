import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:sol_car/common_toast_widgets/common.dart';
import 'package:sol_car/model/technician.dart';

class TechAdmin extends StatefulWidget {
  const TechAdmin({super.key});

  @override
  State<TechAdmin> createState() => _TechAdminState();
}

class _TechAdminState extends State<TechAdmin> {
  /*Initialize Converter*/
  final FirebaseTechnicianConverter converter = FirebaseTechnicianConverter();

  Future<void> _deleteTech(String uid) async {
    /*Delete Tech UID */
    if (!mounted) return;
    Navigator.pop(context);
    await converter.techRef.doc(uid).delete();
    
    showToastMessage("¡Registro Eliminado!");
  }

  Future<void> _deleteDialog(String uid) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            "¿Seguro que deseas eliminar este registro?",
            textAlign: TextAlign.center,
          ),
          actions: <Widget>[
            TextButton(
                onPressed: () => _deleteTech(uid),
                child: const Text("Aceptar")),
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancelar"))
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot<TechnicianData>>(
          stream: converter.techRef.snapshots(),
          builder: (BuildContext context,
              AsyncSnapshot<QuerySnapshot<TechnicianData>> snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Something went wrong'));
            } else if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            List<TechnicianData> techList =
                snapshot.data!.docs.map((doc) => doc.data()).toList();
            return techList.isEmpty
                ? const Center(
                    child: Text(
                    "¡No hay Tecnicos!",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ))
                : ListView.builder(
                    itemCount: techList.length,
                    itemBuilder: (context, index) {
                      TechnicianData tech = techList[index];
                      return ListTile(
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tech.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          trailing: GestureDetector(
                            onTap: () => _deleteDialog(tech.uid),
                            child: const Icon(Icons.delete),
                          ));
                    },
                  );
          }),
    );
  }
}
