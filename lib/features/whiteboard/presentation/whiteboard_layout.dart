import 'package:flutter/material.dart';
import '../../canvas/presentation/canvas_widget.dart'; // Import CanvasWidget

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../canvas/application/canvas_controller.dart';
import '../../canvas/domain/shape_model.dart';

class WhiteboardLayout extends ConsumerWidget {
  const WhiteboardLayout({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(canvasControllerProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Canvas Layer
          const Positioned.fill(child: CanvasWidget()),

          // Toolbar
          Positioned(
            left: 10,
            top: 50,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(2, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.black),
                    onPressed: () => notifier.setColor(Colors.black),
                    tooltip: "Black Pen",
                  ),
                  const SizedBox(height: 10),
                  IconButton(
                    icon: const Icon(Icons.brush, color: Colors.blue),
                    onPressed: () => notifier.setColor(Colors.blue),
                    tooltip: "Blue Pen",
                  ),
                  const SizedBox(height: 10),
                  IconButton(
                    icon: const Icon(Icons.check_box_outline_blank),
                    onPressed: () => notifier.addShape(ShapeType.rectangle),
                    tooltip: "Rectangle",
                  ),
                  const SizedBox(height: 10),
                  IconButton(
                    icon: const Icon(Icons.circle_outlined),
                    onPressed: () => notifier.addShape(ShapeType.circle),
                    tooltip: "Circle",
                  ),
                  const SizedBox(height: 10),
                  IconButton(
                    icon: const Icon(Icons.undo),
                    onPressed: () => notifier.undo(),
                    tooltip: "Undo",
                  ),
                  const SizedBox(height: 10),
                  IconButton(
                    icon: const Icon(Icons.delete_forever, color: Colors.red),
                    onPressed: () => notifier.clear(),
                    tooltip: "Clear All",
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
