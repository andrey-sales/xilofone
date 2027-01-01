import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'note.dart';

const double screwPosition = 0.74;

class XylophoneBar extends StatelessWidget {
  const XylophoneBar({
    super.key,
    required this.note,
    required this.direction,
    required this.lengthFactor,
    required this.strike,
    required this.showKeyHint,
    required this.onSemanticTap,
  });

  final Note note;
  final Axis direction;
  final double lengthFactor;
  final Animation<double> strike;
  final bool showKeyHint;
  final VoidCallback onSemanticTap;

  @override
  Widget build(BuildContext context) {
    final vertical = direction == Axis.vertical;
    final showRings = !MediaQuery.disableAnimationsOf(context);

    return Semantics(
      button: true,
      label: 'Nota ${note.name}',
      onTap: onSemanticTap,
      excludeSemantics: true,
      child: FractionallySizedBox(
        widthFactor: vertical ? 0.84 : lengthFactor,
        heightFactor: vertical ? lengthFactor : 0.84,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final thickness = vertical
                ? constraints.maxWidth
                : constraints.maxHeight;
            final depth = (thickness * 0.12).clamp(5.0, 12.0);
            final labels = [
              Text(
                note.name,
                style: TextStyle(
                  color: note.ink,
                  fontSize: (thickness * 0.34).clamp(16.0, 34.0),
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              if (showKeyHint)
                _KeyHint(note: note, size: (thickness * 0.3).clamp(18.0, 30.0)),
            ];

            return AnimatedBuilder(
              animation: strike,
              builder: (context, label) {
                final press = math.pow(1 - strike.value, 3).toDouble();
                return CustomPaint(
                  painter: _BarPainter(
                    note: note,
                    direction: direction,
                    depth: depth,
                    press: press,
                    progress: showRings ? strike.value : 1,
                  ),
                  child: Transform.translate(
                    offset: Offset(0, depth * press),
                    child: label,
                  ),
                );
              },
              child: Align(
                alignment: vertical
                    ? const Alignment(0, 0.45)
                    : Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Flex(
                    direction: direction,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 10,
                    children: labels,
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

class _KeyHint extends StatelessWidget {
  const _KeyHint({required this.note, required this.size});

  final Note note;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: note.shade.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: Text(
        note.keyHint,
        style: TextStyle(
          color: note.ink,
          fontSize: size * 0.55,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.note,
    required this.direction,
    required this.depth,
    required this.press,
    required this.progress,
  });

  final Note note;
  final Axis direction;
  final double depth;
  final double press;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final vertical = direction == Axis.vertical;
    final thickness = vertical ? size.width : size.height;
    final radius = Radius.circular(thickness * 0.28);
    final body = RRect.fromRectAndRadius(Offset.zero & size, radius);
    final face = body.shift(Offset(0, depth * press));
    final paint = Paint();

    canvas
      ..drawRRect(body.shift(Offset(0, depth)), paint..color = note.shade)
      ..drawRRect(
        face,
        paint..color = Color.lerp(note.color, Colors.white, press * 0.35)!,
      );

    final inset = thickness * 0.14;
    final gloss = vertical
        ? Rect.fromLTWH(inset, inset * 1.6, inset, size.height - inset * 3.2)
        : Rect.fromLTWH(inset * 1.6, inset, size.width - inset * 3.2, inset);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        gloss.shift(Offset(0, depth * press)),
        Radius.circular(inset / 2),
      ),
      paint..color = Colors.white.withValues(alpha: 0.28),
    );

    final center = face.center;
    final screw = (thickness * 0.1).clamp(4.0, 9.0);
    for (final side in const [-1, 1]) {
      final offset = vertical
          ? Offset(0, side * size.height * screwPosition / 2)
          : Offset(side * size.width * screwPosition / 2, 0);
      canvas
        ..drawCircle(
          center + offset + Offset(0, screw * 0.3),
          screw * 1.2,
          paint..color = note.shade,
        )
        ..drawCircle(
          center + offset,
          screw,
          paint..color = const Color(0xFFF4EFE6),
        );
    }

    if (progress >= 1) return;
    canvas
      ..save()
      ..clipRRect(face);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness * 0.07;
    for (final delay in const [0.0, 0.18]) {
      final t = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (t == 0) continue;
      canvas.drawCircle(
        center,
        size.longestSide * 0.5 * Curves.easeOut.transform(t),
        ring..color = Colors.white.withValues(alpha: 0.7 * (1 - t)),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BarPainter oldDelegate) =>
      note != oldDelegate.note ||
      direction != oldDelegate.direction ||
      depth != oldDelegate.depth ||
      press != oldDelegate.press ||
      progress != oldDelegate.progress;
}
