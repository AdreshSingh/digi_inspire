import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

abstract class BoardObject {
  String get id;
  Offset get position;
  double get rotation;
  double get scale;
  bool get isSelected;

  bool contains(Offset point);

  BoardObject copyWith({
    Offset? position,
    double? rotation,
    double? scale,
    bool? isSelected,
  });
}
