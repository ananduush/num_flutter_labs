import 'package:flutter/material.dart';

class Item {
  const Item({
    required this.name,
    required this.totalPriceCents,
    required this.uid,
    required this.imageProvider,
  });
  
  final String name;
  final int totalPriceCents;
  final String uid;
  final ImageProvider imageProvider;
  
  String get formattedTotalItemPrice =>
      '\$${(totalPriceCents / 100.0).toStringAsFixed(2)}';
}