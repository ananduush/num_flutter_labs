import 'package:flutter/material.dart';
import 'item.dart';

class Customer {
  Customer({
    required this.name,
    required this.imageProvider,
    List<Item>? items,
  }) : items = items ?? <Item>[];
  
  final String name;
  final ImageProvider imageProvider;
  final List<Item> items;
}