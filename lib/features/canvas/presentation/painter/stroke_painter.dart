import 'package:flutter/material.dart';
import 'package:perfect_freehand/perfect_freehand.dart';
import '../../domain/board_object.dart';
import '../../domain/stroke_model.dart';
import '../../domain/shape_model.dart';

class StrokePainter extends CustomPainter {
  final List<BoardObject> objects;
  final StrokeObject? currentStroke;

  StrokePainter({required this.objects, this.currentStroke});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw objects
    for (final object in objects) {
      if (object is StrokeObject) {
        _drawStroke(canvas, object);
      } else if (object is ShapeObject) {
        _drawShape(canvas, object);
      }
    }

    // Draw current stroke
    if (currentStroke != null) {
      _drawStroke(canvas, currentStroke!);
    }

    // Draw Selection Box
    for (final object in objects) {
      if (object.isSelected) {
        _drawSelectionBox(canvas, object);
      }
    }
  }

  void _drawSelectionBox(Canvas canvas, BoardObject object) {
    final paint = Paint()
      ..color = Colors.blueAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    Rect bounds = Rect.zero;

    if (object is ShapeObject) {
      bounds = object.position & object.size;
    } else if (object is StrokeObject && object.points.isNotEmpty) {
      double minX = double.infinity, minY = double.infinity;
      double maxX = double.negativeInfinity, maxY = double.negativeInfinity;
      for (final p in object.points) {
        if (p.dx < minX) minX = p.dx;
        if (p.dy < minY) minY = p.dy;
        if (p.dx > maxX) maxX = p.dx;
        if (p.dy > maxY) maxY = p.dy;
      }
      bounds = Rect.fromLTRB(minX, minY, maxX, maxY);
    }

    if (bounds != Rect.zero) {
      canvas.drawRect(bounds.inflate(5), paint);
      // Draw handles (corners)
      final handlePaint = Paint()..color = Colors.white;
      final handleBorder = Paint()
        ..color = Colors.blueAccent
        ..style = PaintingStyle.stroke;

      for (final offset in [
        bounds.topLeft,
        bounds.topRight,
        bounds.bottomLeft,
        bounds.bottomRight,
      ]) {
        canvas.drawCircle(offset, 4, handlePaint);
        canvas.drawCircle(offset, 4, handleBorder);
      }
    }
  }

  void _drawShape(Canvas canvas, ShapeObject shape) {
    final paint = Paint()
      ..color = shape.color
      ..style = shape.filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = shape.strokeWidth;

    canvas.save();
    canvas.translate(shape.position.dx, shape.position.dy);
    canvas.rotate(shape.rotation);
    canvas.scale(shape.scale);

    switch (shape.shapeType) {
      case ShapeType.rectangle:
        canvas.drawRect(Offset.zero & shape.size, paint);
        break;
      case ShapeType.circle:
        final center = Offset(shape.size.width / 2, shape.size.height / 2);
        final radius = shape.size.width / 2;
        canvas.drawCircle(center, radius, paint);
        break;
      case ShapeType.line:
        canvas.drawLine(
          Offset.zero,
          Offset(shape.size.width, shape.size.height),
          paint,
        );
        break;
      default:
        break;
    }
    canvas.restore();
  }

  void _drawStroke(Canvas canvas, StrokeObject stroke) {
    if (stroke.points.isEmpty) return;

    final outlinePoints = getStroke(stroke.points, options: stroke.options);

    final path = Path();
    if (outlinePoints.isEmpty) return;

    path.moveTo(outlinePoints[0].dx, outlinePoints[0].dy);
    for (int i = 1; i < outlinePoints.length; i++) {
      path.lineTo(outlinePoints[i].dx, outlinePoints[i].dy);
    }
    path.close();

    final paint = Paint()..color = stroke.color;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant StrokePainter oldDelegate) {
    return oldDelegate.objects != objects ||
        oldDelegate.currentStroke != currentStroke;
  }
}
