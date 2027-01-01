import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'note.dart';
import 'xylophone_bar.dart';

bool get hasPhysicalKeyboard => switch (defaultTargetPlatform) {
  TargetPlatform.android || TargetPlatform.iOS => false,
  _ => true,
};

class XylophoneBoard extends StatefulWidget {
  const XylophoneBoard({super.key, required this.onNotePressed});

  final ValueChanged<int> onNotePressed;

  @override
  State<XylophoneBoard> createState() => _XylophoneBoardState();
}

class _XylophoneBoardState extends State<XylophoneBoard>
    with TickerProviderStateMixin {
  late final List<AnimationController> _strikes = [
    for (final _ in notes)
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 550),
        value: 1,
      ),
  ];
  final Map<int, int?> _noteUnderPointer = {};

  @override
  void dispose() {
    for (final strike in _strikes) {
      strike.dispose();
    }
    super.dispose();
  }

  void _strike(int index) {
    widget.onNotePressed(notes[index].number);
    _strikes[index].forward(from: 0);
  }

  void _trackPointer(PointerEvent event, Size size, Axis direction) {
    final position = event.localPosition;
    final fraction = direction == Axis.horizontal
        ? position.dx / size.width
        : position.dy / size.height;
    final index = size.contains(position)
        ? (fraction * notes.length).floor()
        : null;
    final previous = _noteUnderPointer[event.pointer];
    _noteUnderPointer[event.pointer] = index;

    if (index == null || index == previous) return;
    if (previous == null) return _strike(index);
    final step = (index - previous).sign;
    for (var i = previous + step; i != index + step; i += step) {
      _strike(i);
    }
  }

  void _releasePointer(PointerEvent event) =>
      _noteUnderPointer.remove(event.pointer);

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        for (final (index, note) in notes.indexed)
          for (final key in note.shortcuts)
            SingleActivator(key, includeRepeats: false): () => _strike(index),
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final direction = constraints.maxWidth > constraints.maxHeight
                ? Axis.horizontal
                : Axis.vertical;
            final size = constraints.constrain(
              direction == Axis.horizontal
                  ? Size(math.min(constraints.maxHeight * 1.9, 1200), 640)
                  : Size(560, math.min(constraints.maxWidth * 2.4, 1000)),
            );
            return Center(
              child: SizedBox.fromSize(
                size: size,
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (e) => _trackPointer(e, size, direction),
                  onPointerMove: (e) => _trackPointer(e, size, direction),
                  onPointerUp: _releasePointer,
                  onPointerCancel: _releasePointer,
                  child: CustomPaint(
                    painter: _RailsPainter(direction),
                    child: Flex(
                      direction: direction,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (index, note) in notes.indexed)
                          Expanded(
                            child: XylophoneBar(
                              note: note,
                              direction: flipAxis(direction),
                              lengthFactor: barLength(index.toDouble()),
                              strike: _strikes[index],
                              showKeyHint: hasPhysicalKeyboard,
                              onSemanticTap: () => _strike(index),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

double barLength(double index) => 0.94 - index * 0.065;

class _RailsPainter extends CustomPainter {
  const _RailsPainter(this.direction);

  final Axis direction;

  @override
  void paint(Canvas canvas, Size size) {
    final horizontal = direction == Axis.horizontal;
    final main = horizontal ? size.width : size.height;
    final cross = horizontal ? size.height : size.width;
    final lane = main / notes.length;
    final thickness = (lane * 0.2).clamp(8.0, 22.0);

    Offset point(double along, int side) {
      final length = barLength(along / lane - 0.5);
      final across = cross / 2 + side * cross * length * screwPosition / 2;
      return horizontal ? Offset(along, across) : Offset(across, along);
    }

    final paint = Paint()
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;
    for (final side in const [-1, 1]) {
      final start = point(-thickness * 0.3, side);
      final end = point(main + thickness * 0.3, side);
      final drop = Offset(0, thickness / 2);
      canvas
        ..drawLine(
          start + drop,
          end + drop,
          paint..color = const Color(0xFF0D0820),
        )
        ..drawLine(start, end, paint..color = const Color(0xFF8A5A3C));
    }
  }

  @override
  bool shouldRepaint(_RailsPainter oldDelegate) =>
      direction != oldDelegate.direction;
}
