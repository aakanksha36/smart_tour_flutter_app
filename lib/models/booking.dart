import 'package:flutter/material.dart';

class Booking {
  final String id;
  final String name;
  final String phone;
  final int travelers;
  final String packageTitle;
  final DateTime travelDate;
  final TimeOfDay reminderTime;
  final double totalPrice;
  final String status;

  Booking({
    required this.id,
    required this.name,
    required this.phone,
    required this.travelers,
    required this.packageTitle,
    required this.travelDate,
    required this.reminderTime,
    required this.totalPrice,
    this.status = 'confirmed',
  });
}
