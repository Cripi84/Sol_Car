import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sol_car/common_toast_widgets/common.dart';
import 'package:sol_car/model/car.dart';

class CreateEdit extends StatefulWidget {
  const CreateEdit({super.key, required this.edit, this.editCar});
  final bool edit;
  final CarData? editCar;
  @override
  State<CreateEdit> createState() => _CreateEditState();
}

class _CreateEditState extends State<CreateEdit> {
  /*Initialize Converter*/
  final FirebaseCarConverter converter = FirebaseCarConverter();
  /*Variables*/
  int currentYear = DateTime.now().year;
  final formkey = GlobalKey<FormState>();
  final TextEditingController clientName = TextEditingController();
  final TextEditingController clientIdentity = TextEditingController();
  final TextEditingController clientCellphone = TextEditingController();
  final TextEditingController plate = TextEditingController();
  final TextEditingController label = TextEditingController();
  final TextEditingController model = TextEditingController();
  final TextEditingController year = TextEditingController();
  final TextEditingController color = TextEditingController();
  final TextEditingController uid = TextEditingController();
  //X File
  XFile? mediaFile;
  //Control Image Upload
  bool imgbool = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _assignValues();
  }

//Assign Values
  void _assignValues() {
    if (widget.edit) {
      clientName.text = widget.editCar!.clientName;
      clientIdentity.text = widget.editCar!.clientIdentity;
      clientCellphone.text = widget.editCar!.clientCellphone;
      plate.text = widget.editCar!.plate;
      label.text = widget.editCar!.label;
      model.text = widget.editCar!.model;
      year.text = widget.editCar!.year;
      color.text = widget.editCar!.color;
    }
  }

  void _setImageFile(XFile? value) {
    setState(() {
      mediaFile = value;
    });
  }

  //Firebase Reference IMG
  Future<String> uploadImg() async {
    //Unique ImageName
    String uniqueFileName = DateTime.now().millisecondsSinceEpoch.toString();
    //Root Reference
    Reference referenceRoot = FirebaseStorage.instance.ref();
    //File Location
    Reference referenceDirImages = referenceRoot.child('Images/Car_Imgs');
    //Reference Image to upload
    Reference referenceImagetoupload = referenceDirImages.child(uniqueFileName);
    try {
      setState(() {
        imgbool = true;
      });
      await referenceImagetoupload.putFile(File(mediaFile!.path));
      String imageurl = await referenceImagetoupload.getDownloadURL();
      return imageurl;
    } catch (e) {
      showToastMessage("$e");
    }
    return "";
  }

  //Create Car
  Future<void> _createCar(CarData car) async {
    /*Add Car*/
    await converter.carRef.doc(car.uid).set(car);
    /*Pop to Menu*/
    if (!mounted) return;
    Navigator.pop(context);
    /*Alert*/
    showToastMessage("¡Registro Agregado!");
  }

  //Edit Car
  Future<void> _editCar(CarData car) async {
    //Assign New Values
    await converter.carRef.doc(car.uid).update(car.toJson());
    if (!mounted) return;
    Navigator.pop(context);
    Navigator.pop(context);
    showToastMessage("¡Registro Actualizado!");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.edit ? "Editar Registro" : "Crear Registro"),
        centerTitle: true,
      ),
      body: imgbool
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Form(
                    key: formkey,
                    child: Column(
                      children: [
                        const SizedBox(
                          height: 5,
                        ),
                        widget.edit
                            ? CircleAvatar(
                                radius: 60,
                                backgroundImage:
                                    NetworkImage(widget.editCar!.url),
                              )
                            : GestureDetector(
                                onTap: () async {
                                  try {
                                    ImagePicker picker = ImagePicker();
                                    //Source (Gallery or Camera)
                                    XFile? file = await picker.pickImage(
                                      source: ImageSource.camera,
                                    );
                                    _setImageFile(file);
                                  } catch (e) {
                                    showToastMessage("$e");
                                  }
                                },
                                child: CircleAvatar(
                                    radius: 60,
                                    backgroundImage: mediaFile != null
                                        ? FileImage(File(mediaFile!.path))
                                        : null,
                                    child: mediaFile == null
                                        ? const Icon(
                                            Icons.camera_alt_rounded,
                                            size: 70,
                                          )
                                        : null),
                              ),
                        TextFormField(
                          controller: clientName,
                          decoration: const InputDecoration(
                              labelText: "Nombre del Cliente:"),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Por favor ingresa el nombre del cliente';
                            } else if (value.length < 3 || value.length > 20) {
                              return 'El nombre debe tener entre 3 y 20 caracteres';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: clientIdentity,
                          decoration: const InputDecoration(
                              labelText: "Nm Identidad del Cliente:"),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Por favor ingresa el número de identidad';
                            } else if (value.length < 13 || value.length > 13) {
                              return 'El número de identidad debe tener 13 números';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: clientCellphone,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: "Nm Teléfono del Cliente:"),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Por favor ingresa el teléfono';
                            } else if (value.length < 8 || value.length > 8) {
                              return 'El telefono debe tener 8 números';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: plate,
                          decoration:
                              const InputDecoration(labelText: "Placa:"),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Por favor ingresa la placa';
                            } else if (value.length != 7 ||
                                value.contains(' ')) {
                              return 'La placa debe contener 7 caracteres sin espacios';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: label,
                          decoration:
                              const InputDecoration(labelText: "Marca:"),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Por favor ingresa la marca';
                            } else if (value.length < 3 || value.length > 20) {
                              return 'La marca debe tener entre 3 y 20 caracteres';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: model,
                          decoration:
                              const InputDecoration(labelText: "Modelo:"),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Por favor ingresa el modelo';
                            } else if (value.length < 3 || value.length > 20) {
                              return 'El modelo debe tener entre 3 y 20 caracteres';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: year,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: "Año:"),
                          validator: (value) {
                            /*Regular Expresion*/
                            RegExp numberRegex = RegExp(r'^[1-9]\d*$');
                            if (value!.isEmpty) {
                              return 'Por favor ingresa el año';
                            } else if (!numberRegex.hasMatch(value)) {
                              return 'Solo se permiten numeros';
                            } else if (value.length != 4) {
                              return 'El año debe tener 4 números';
                            } else if (int.parse(value) > currentYear + 1) {
                              return 'El año no puede ser en el futuro';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: color,
                          decoration:
                              const InputDecoration(labelText: "Color:"),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Por favor ingresa el color';
                            } else if (value.length < 3 || value.length > 20) {
                              return 'El color debe tener entre 3 y 20 caracteres';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () async {
                            if (formkey.currentState!.validate()) {
                              //Validate File
                              if (!widget.edit && mediaFile == null) {
                                return showToastMessage(
                                    "¡Selecione una imagen!");
                              }

                              //Reference
                              DocumentReference docRef = FirebaseFirestore
                                  .instance
                                  .collection('cars')
                                  .doc();
                              //Model
                              CarData car = CarData(
                                  uid: widget.edit
                                      ? widget.editCar!.uid
                                      : docRef.id,
                                  clientName: clientName.text,
                                  clientIdentity: clientIdentity.text,
                                  clientCellphone: clientCellphone.text,
                                  plate: plate.text,
                                  label: label.text,
                                  model: model.text,
                                  year: year.text,
                                  color: color.text,
                                  diagnostic: widget.edit
                                      ? widget.editCar!.diagnostic
                                      : "",
                                  billing: widget.edit
                                      ? widget.editCar!.billing
                                      : "",
                                  technician: widget.edit
                                      ? widget.editCar!.technician
                                      : "",
                                  url: widget.edit
                                      ? widget.editCar!.url
                                      : await uploadImg(),
                                  payment: widget.edit
                                      ? widget.editCar!.payment
                                      : "",
                                  finalOrder: widget.edit
                                      ? widget.editCar!.finalOrder
                                      : false);
                              //Verified Edit
                              if (widget.edit) {
                                _editCar(car);
                              } else {
                                _createCar(car);
                              }
                            }
                          },
                          child: Container(
                            width: MediaQuery.of(context).size.width,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(10)),
                            child: Text(
                              widget.edit ? "Editar Carro" : "Crear Carro",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        )
                      ],
                    ),
                  )),
            ),
    );
  }
}
