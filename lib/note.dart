import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class Note {
  const Note({
    required this.number,
    required this.name,
    required this.color,
    required this.shade,
    required this.shortcuts,
    this.ink = Colors.white,
  });

  final int number;
  final String name;
  final Color color;
  final Color shade;
  final Color ink;
  final List<LogicalKeyboardKey> shortcuts;

  String get keyHint => shortcuts.last.keyLabel;
}

const List<Note> notes = [
  Note(
    number: 1,
    name: 'Dó',
    color: Color(0xFFF0544A),
    shade: Color(0xFFB23530),
    shortcuts: [
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.numpad1,
      LogicalKeyboardKey.keyA,
    ],
  ),
  Note(
    number: 2,
    name: 'Ré',
    color: Color(0xFFA03BB5),
    shade: Color(0xFF6F2380),
    shortcuts: [
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.numpad2,
      LogicalKeyboardKey.keyS,
    ],
  ),
  Note(
    number: 3,
    name: 'Mi',
    color: Color(0xFFFFDD45),
    shade: Color(0xFFC9A41F),
    ink: Color(0xFF4A3B00),
    shortcuts: [
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.numpad3,
      LogicalKeyboardKey.keyD,
    ],
  ),
  Note(
    number: 4,
    name: 'Fá',
    color: Color(0xFF3F9BF5),
    shade: Color(0xFF2468B5),
    shortcuts: [
      LogicalKeyboardKey.digit4,
      LogicalKeyboardKey.numpad4,
      LogicalKeyboardKey.keyF,
    ],
  ),
  Note(
    number: 5,
    name: 'Sol',
    color: Color(0xFF56B95B),
    shade: Color(0xFF36803B),
    shortcuts: [
      LogicalKeyboardKey.digit5,
      LogicalKeyboardKey.numpad5,
      LogicalKeyboardKey.keyG,
    ],
  ),
  Note(
    number: 6,
    name: 'Lá',
    color: Color(0xFF1FA597),
    shade: Color(0xFF12706A),
    shortcuts: [
      LogicalKeyboardKey.digit6,
      LogicalKeyboardKey.numpad6,
      LogicalKeyboardKey.keyH,
    ],
  ),
  Note(
    number: 7,
    name: 'Si',
    color: Color(0xFFA03BB5),
    shade: Color(0xFF6F2380),
    shortcuts: [
      LogicalKeyboardKey.digit7,
      LogicalKeyboardKey.numpad7,
      LogicalKeyboardKey.keyJ,
    ],
  ),
];
