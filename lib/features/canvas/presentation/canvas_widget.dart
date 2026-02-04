import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfect_freehand/perfect_freehand.dart';
import 'dart:ui'; // For PointerDeviceKind
import '../application/canvas_controller.dart';
import '../domain/shape_model.dart';
import 'painter/stroke_painter.dart';

class CanvasWidget extends ConsumerWidget {
  const CanvasWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canvasState = ref.watch(canvasControllerProvider);
    final notifier = ref.read(canvasControllerProvider.notifier);

    return GestureDetector(
      onTapUp: (details) {
        if (canvasState.activeTool == ToolType.selector) {
          notifier.handleTap(details.localPosition);
        } else if (canvasState.activeTool == ToolType.shapeRect) {
          notifier.addShape(ShapeType.rectangle); // For now, just click to add
          notifier.setTool(ToolType.selector); // Auto switch
        } else if (canvasState.activeTool == ToolType.shapeCircle) {
          notifier.addShape(ShapeType.circle);
          notifier.setTool(ToolType.selector);
        }
      },
      onPanStart: (details) {
        if (canvasState.activeTool != ToolType.pen) return;

        final point = PointVector(
          details.localPosition.dx,
          details.localPosition.dy,
          (details.kind == PointerDeviceKind.stylus)
              ? 0.5
              : 0.5, // Pressure often needs custom handling or checks
        );
        notifier.startStroke(point);
      },
      onPanUpdate: (details) {
        // Pressure is not always available in standard GestureDetector details without some work or accessing 'original' packet
        // For now, we use default pressure or simulate it.
        // Actually, onPanUpdate details (DragUpdateDetails) doesn't have 'pressure'.
        // We might need Listener -> onPointerMove to get pressure.

        final point = PointVector(
          details.localPosition.dx,
          details.localPosition.dy,
          0.5,
        );
        notifier.updateStroke(point);
      },
      onPanEnd: (details) {
        notifier.endStroke();
      },
      child: CustomPaint(
        painter: StrokePainter(
          objects: canvasState.objects,
          currentStroke: canvasState.currentStroke,
        ),
        child: Container(
          color: Colors.transparent,
          width: double.infinity,
          height: double.infinity,
        ),
      ),
    );
  }
}

// Helper to fix PointerDeviceKind reference if needed, but standard flutter 'ui' or 'gestures' should work.
// Actually GestureDetector details use standard PointerDeviceKind.
// Wait, 'androidx.pointer' is definitely wrong. It should be straight from Flutter.
