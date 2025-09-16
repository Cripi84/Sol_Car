import 'package:cloud_firestore/cloud_firestore.dart';

class CarData {
  String uid;
  final String clientName;
  final String clientIdentity;
  final String clientCellphone;
  final String plate;
  final String label;
  final String model;
  final String year;
  final String color;
  final String diagnostic;
  final String billing;
  final String technician;
  final String url;
  final String payment;
  final bool finalOrder;

  CarData(
      {required this.uid,
      required this.clientName,
      required this.clientIdentity,
      required this.clientCellphone,
      required this.plate,
      required this.label,
      required this.model,
      required this.year,
      required this.color,
      required this.diagnostic,
      required this.billing,
      required this.technician,
      required this.url,
      required this.payment,
      required this.finalOrder});

  CarData.fromJson(Map<String, Object?> json)
      : this(
          uid: json['uid']! as String,
          clientName: json['clientName']! as String,
          clientIdentity: json['clientIdentity']! as String,
          clientCellphone: json['clientCellphone']! as String,
          plate: json['plate']! as String,
          label: json['label']! as String,
          model: json['model']! as String,
          year: json['year']! as String,
          color: json['color']! as String,
          diagnostic: json['diagnostic']! as String,
          billing: json['billing']! as String,
          technician: json['technician']! as String,
          url: json['url']! as String,
          payment: json['payment']! as String,
          finalOrder: json['finalOrder']! as bool,
        );

  Map<String, Object?> toJson() {
    return {
      'uid': uid,
      'clientName': clientName,
      'clientIdentity': clientIdentity,
      'clientCellphone': clientCellphone,
      'plate': plate,
      'label': label,
      'model': model,
      'year': year,
      'color': color,
      'diagnostic': diagnostic,
      'billing': billing,
      'technician': technician,
      'url': url,
      'payment': payment,
      'finalOrder': finalOrder,
    };
  }
}

class FirebaseCarConverter {
  /*Converter CRUD*/
  final carRef =
      FirebaseFirestore.instance.collection('cars').withConverter<CarData>(
            fromFirestore: (snapshot, _) => CarData.fromJson(snapshot.data()!),
            toFirestore: (cardata, _) => cardata.toJson(),
          );
   final carRegRef =
      FirebaseFirestore.instance.collection('carsRegister').withConverter<CarData>(
            fromFirestore: (snapshot, _) => CarData.fromJson(snapshot.data()!),
            toFirestore: (cardata, _) => cardata.toJson(),
          );        
  Stream<QuerySnapshot<CarData>> getCarsByIdentity(String identity) {
    return carRef.where('clientIdentity', isEqualTo: identity).snapshots();
  }
}
