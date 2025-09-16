import 'package:flutter/material.dart';

class ProductsClient extends StatefulWidget {
  const ProductsClient({super.key});

  @override
  State<ProductsClient> createState() => _ProductsClientState();
}

class _ProductsClientState extends State<ProductsClient> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text("Productos Proximamente"),),
    );
  }
}