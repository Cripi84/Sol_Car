import 'package:cloud_firestore/cloud_firestore.dart';

class TechnicianData {
  final String uid;
  final String name;
  TechnicianData({required this.name, required this.uid});

  TechnicianData.fromJson(Map<String, Object?> json)
      : this(
          name: json['name']! as String,
          uid: json['uid']! as String,
        );

  Map<String, Object?> toJson() {
    return {
      'name': name,
      'uid': uid,
    };
  }
}

class FirebaseTechnicianConverter {
  /*Converter CRUD*/
  final techRef = FirebaseFirestore.instance
      .collection('technicians')
      .withConverter<TechnicianData>(
        fromFirestore: (snapshot, _) =>
            TechnicianData.fromJson(snapshot.data()!),
        toFirestore: (techdata, _) => techdata.toJson(),
      );
}
