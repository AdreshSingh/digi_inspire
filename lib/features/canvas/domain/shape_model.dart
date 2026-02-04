import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'board_object.dart';

enum ShapeType { rectangle, circle, line, arrow }

class ShapeObject implements BoardObject {
  @override
  final String id;
  @override
  final Offset position;
  @override
  final double rotation;
  @override
  final double scale;
  @override
  final bool isSelected;

  final ShapeType shapeType;
  final Size size;
  final Color color;
  final double strokeWidth;
  final bool filled;

  ShapeObject({
    String? id,
    this.position = Offset.zero,
    this.rotation = 0.0,
    this.scale = 1.0,
    this.isSelected = false,
    required this.shapeType,
    required this.size,
    required this.color,
    this.strokeWidth = 2.0,
    this.filled = false,
  }) : id = id ?? const Uuid().v4();

  @override
  bool contains(Offset point) {
    // Check if point is inside the shape bounds
    // taking into account position
    final rect = position & size;
    // Note: If we had rotation, we'd need to inverse transform the point.
    // For now, assuming 0 rotation for hit test simplicity or aligned rects.
    return rect.contains(point);
  }

  @override
  ShapeObject copyWith({
    String? id,
    Offset? position,
    double? rotation,
    double? scale,
    bool? isSelected,
    ShapeType? shapeType,
    Size? size,
    Color? color,
    double? strokeWidth,
    bool? filled,
  }) {
    return ShapeObject(
      id: id ?? this.id,
      position: position ?? this.position,
      rotation: rotation ?? this.rotation,
      scale: scale ?? this.scale,
      isSelected: isSelected ?? this.isSelected,
      shapeType: shapeType ?? this.shapeType,
      size: size ?? this.size,
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      filled: filled ?? this.filled,
    );
  }
}
