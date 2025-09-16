import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

void showToastMessage(String message) {
  toastification.show(
    // optional if you use ToastificationWrapper
    title: Text(message),
    alignment: Alignment.topCenter,
    autoCloseDuration: const Duration(seconds: 5),
    borderRadius: BorderRadius.circular(10),
    showProgressBar: false
  );
}

