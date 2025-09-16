import 'package:flutter/material.dart';

class ServiceClient extends StatefulWidget {
  const ServiceClient({super.key});

  @override
  State<ServiceClient> createState() => _ServiceClientState();
}

class _ServiceClientState extends State<ServiceClient> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text("Servicios Proximamente"),
      ),
    );
  }
}
