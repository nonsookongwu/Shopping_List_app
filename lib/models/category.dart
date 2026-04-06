import 'package:flutter/material.dart';

enum Categories{diary, fruit, meat, vegetables, carbs, dairy, sweets, spices, convenience, hygiene, other}

class Category {
  const Category(this.categoryName, this.color);

  final String categoryName;
  final Color color;

  @override
  String toString() {
    return categoryName;
  }

}