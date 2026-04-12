import 'package:flutter/material.dart';

class ReorderControls extends StatelessWidget {
  const ReorderControls({
    super.key,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.moveUp,
    required this.moveDown,
    this.enabledColor = Colors.black,
    this.disabledColor = Colors.black26,
  });

  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback moveUp;
  final VoidCallback moveDown;
  final Color enabledColor;
  final Color disabledColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.keyboard_arrow_up),
          color: canMoveUp ? enabledColor : disabledColor,
          onPressed: canMoveUp ? moveUp : null,
          constraints: const BoxConstraints(maxHeight: 30, maxWidth: 50),
        ),
        IconButton(
          icon: const Icon(Icons.keyboard_arrow_down),
          color: canMoveDown ? enabledColor : disabledColor,
          onPressed: canMoveDown ? moveDown : null,
          constraints: const BoxConstraints(maxHeight: 30, maxWidth: 50),
        ),
      ],
    );
  }
}
