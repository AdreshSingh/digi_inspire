import 'package:flutter/material.dart';
import 'package:perfect_freehand/perfect_freehand.dart';
import 'package:uuid/uuid.dart';
import 'board_object.dart';

class StrokeObject implements BoardObject {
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

  final List<PointVector> points;
  final Color color;
  final double size;
  final StrokeOptions options;

  StrokeObject({
    String? id,
    this.position = Offset.zero,
    this.rotation = 0.0,
    this.scale = 1.0,
    this.isSelected = false,
    required this.points,
    required this.color,
    required this.size,
    StrokeOptions? options,
  }) : id = id ?? const Uuid().v4(),
       options =
           options ??
           StrokeOptions(
             size: size,
             thinning: 0.5,
             smoothing: 0.5,
             streamline: 0.5,
           );

  @override
  bool contains(Offset point) {
    // Simple bounding box check for now
    if (points.isEmpty) return false;

    double minX = double.infinity;
    double minY = double.infinity;
    double maxX = double.negativeInfinity;
    double maxY = double.negativeInfinity;

    for (final p in points) {
      if (p.dx < minX) minX = p.dx;
      if (p.dy < minY) minY = p.dy;
      if (p.dx > maxX) maxX = p.dx;
      if (p.dy > maxY) maxY = p.dy;
    }

    final rect = Rect.fromLTRB(minX, minY, maxX, maxY).inflate(size / 2);
    return rect.contains(point);
  }

  @override
  StrokeObject copyWith({
    String? id,
    Offset? position,
    double? rotation,
    double? scale,
    bool? isSelected,
    List<PointVector>? points,
    Color? color,
    double? size,
    StrokeOptions? options,
  }) {
    return StrokeObject(
      id: id ?? this.id,
      position: position ?? this.position,
      rotation: rotation ?? this.rotation,
      scale: scale ?? this.scale,
      isSelected: isSelected ?? this.isSelected,
      points: points ?? this.points,
      color: color ?? this.color,
      size: size ?? this.size,
      options: options ?? this.options,
    );
  }
}
