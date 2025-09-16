import 'package:cloud_firestore/cloud_firestore.dart';

class UserData {
  final String name;
  final String lastName;
  final String identity;
  final String emailAdress;
  final String userRol;

  UserData(
      {required this.name,
      required this.lastName,
      required this.identity,
      required this.emailAdress,
      required this.userRol});

  UserData.fromJson(Map<String, Object?> json)
      : this(
          name: json['name']! as String,
          lastName: json['lastName']! as String,
          identity: json['identity']! as String,
          emailAdress: json['emailAdress']! as String,
          userRol: json['userRol']! as String,
        );
  Map<String, Object?> toJson() {
    return {
      'name': name,
      'lastName': lastName,
      'identity': identity,
      'emailAdress': emailAdress,
      'userRol': userRol
    };
  }
}

class FirebaseUserConverter {
  /*Converter CRUD*/
  final userRef =
      FirebaseFirestore.instance.collection('users').withConverter<UserData>(
            fromFirestore: (snapshot, _) => UserData.fromJson(snapshot.data()!),
            toFirestore: (userdata, _) => userdata.toJson(),
          );
  Stream<QuerySnapshot<UserData>> getClients(String rol) {
    return userRef.where('userRol', isEqualTo: rol).snapshots();
  }
}
