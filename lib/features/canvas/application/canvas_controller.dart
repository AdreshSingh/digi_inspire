import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfect_freehand/perfect_freehand.dart';
import '../domain/board_object.dart';
import '../domain/stroke_model.dart';
import '../domain/shape_model.dart'; // Added import for ShapeObject and ShapeType
import 'package:uuid/uuid.dart';

final canvasControllerProvider =
    StateNotifierProvider<CanvasController, CanvasState>((ref) {
      return CanvasController();
    });

enum ToolType { pen, eraser, selector, shapeRect, shapeCircle }

class CanvasState {
  final List<BoardObject> objects;
  final StrokeObject? currentStroke;
  final Color selectedColor;
  final double selectedSize;
  final ToolType activeTool;

  CanvasState({
    this.objects = const [],
    this.currentStroke,
    this.selectedColor = Colors.black,
    this.selectedSize = 5.0,
    this.activeTool = ToolType.pen,
  });

  CanvasState copyWith({
    List<BoardObject>? objects,
    StrokeObject? currentStroke,
    Color? selectedColor,
    double? selectedSize,
    ToolType? activeTool,
  }) {
    return CanvasState(
      objects: objects ?? this.objects,
      currentStroke: currentStroke,
      selectedColor: selectedColor ?? this.selectedColor,
      selectedSize: selectedSize ?? this.selectedSize,
      activeTool: activeTool ?? this.activeTool,
    );
  }
}

class CanvasController extends StateNotifier<CanvasState> {
  CanvasController() : super(CanvasState());

  void setTool(ToolType tool) {
    state = state.copyWith(activeTool: tool);
  }

  void startStroke(PointVector point) {
    if (state.activeTool == ToolType.selector) return;

    if (state.activeTool == ToolType.pen) {
      state = state.copyWith(
        currentStroke: StrokeObject(
          points: [point],
          color: state.selectedColor,
          size: state.selectedSize,
        ),
      );
    }
  }

  void updateStroke(PointVector point) {
    if (state.activeTool == ToolType.selector) return;

    final current = state.currentStroke;
    if (current != null) {
      final updatedPoints = List<PointVector>.from(current.points)..add(point);
      state = state.copyWith(
        currentStroke: current.copyWith(points: updatedPoints),
      );
    }
  }

  void endStroke() {
    if (state.activeTool == ToolType.selector) return;

    final current = state.currentStroke;
    if (current != null) {
      // If creating a stroke, add it
      state = state.copyWith(
        objects: List.from(state.objects)..add(current),
        currentStroke: null, // Clear current
      );
    }
  }

  void setColor(Color color) {
    state = state.copyWith(selectedColor: color);
  }

  void setSize(double size) {
    state = state.copyWith(selectedSize: size);
  }

  void clear() {
    state = CanvasState(
      objects: [],
      selectedColor: state.selectedColor,
      selectedSize: state.selectedSize,
    );
  }

  void undo() {
    if (state.objects.isNotEmpty) {
      state = state.copyWith(objects: List.from(state.objects)..removeLast());
    }
  }

  void addShape(ShapeType type) {
    state = CanvasState(
      objects: List.from(state.objects)
        ..add(
          ShapeObject(
            shapeType: type,
            size: const Size(100, 100),
            color: state.selectedColor,
            position: const Offset(200, 200),
            filled: false,
          ),
        ),
      currentStroke: null,
      selectedColor: state.selectedColor,
      selectedSize: state.selectedSize,
    );
  }

  void handleTap(Offset position) {
    // Find top-most object that contains point
    String? hitId;
    for (int i = state.objects.length - 1; i >= 0; i--) {
      if (state.objects[i].contains(position)) {
        hitId = state.objects[i].id;
        break;
      }
    }

    if (hitId != null) {
      // Toggle selection or single select
      // Let's do single select for now
      final newObjects = state.objects.map((o) {
        return o.copyWith(isSelected: o.id == hitId);
      }).toList();
      state = state.copyWith(objects: newObjects);
    } else {
      // Deselect all
      final newObjects = state.objects
          .map((o) => o.copyWith(isSelected: false))
          .toList();
      state = state.copyWith(objects: newObjects);
    }
  }
}
