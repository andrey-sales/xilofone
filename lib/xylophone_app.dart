import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const List<Color> sevenColors = [
  Colors.red,
  Colors.purple,
  Colors.yellow,
  Colors.blue,
  Colors.green,
  Colors.teal,
  Colors.purple,
];

const List<List<LogicalKeyboardKey>> noteShortcuts = [
  [
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.numpad1,
    LogicalKeyboardKey.keyA,
  ],
  [
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.numpad2,
    LogicalKeyboardKey.keyS,
  ],
  [
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.numpad3,
    LogicalKeyboardKey.keyD,
  ],
  [
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.numpad4,
    LogicalKeyboardKey.keyF,
  ],
  [
    LogicalKeyboardKey.digit5,
    LogicalKeyboardKey.numpad5,
    LogicalKeyboardKey.keyG,
  ],
  [
    LogicalKeyboardKey.digit6,
    LogicalKeyboardKey.numpad6,
    LogicalKeyboardKey.keyH,
  ],
  [
    LogicalKeyboardKey.digit7,
    LogicalKeyboardKey.numpad7,
    LogicalKeyboardKey.keyJ,
  ],
];

bool get hasPhysicalKeyboard => switch (defaultTargetPlatform) {
  TargetPlatform.android || TargetPlatform.iOS => false,
  _ => true,
};

class XylophoneApp extends StatelessWidget {
  const XylophoneApp({super.key, required this.onNotePressed});

  final ValueChanged<int> onNotePressed;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Xilofone',
      debugShowCheckedModeBanner: false,
      home: CallbackShortcuts(
        bindings: {
          for (final (index, keys) in noteShortcuts.indexed)
            for (final key in keys)
              SingleActivator(key, includeRepeats: false): () =>
                  onNotePressed(index + 1),
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            body: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, color) in sevenColors.indexed)
                    XylophoneKey(
                      color: color,
                      note: index + 1,
                      hint: hasPhysicalKeyboard
                          ? '${index + 1}  ${noteShortcuts[index].last.keyLabel}'
                          : null,
                      onPressed: () => onNotePressed(index + 1),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class XylophoneKey extends StatelessWidget {
  const XylophoneKey({
    super.key,
    required this.color,
    required this.note,
    this.hint,
    required this.onPressed,
  });

  final Color color;
  final int note;
  final String? hint;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        label: 'Nota $note',
        child: TextButton(
          style: TextButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.black,
            shape: const RoundedRectangleBorder(),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: onPressed,
          child: ExcludeSemantics(
            child: Text(hint ?? '', style: const TextStyle(fontSize: 18)),
          ),
        ),
      ),
    );
  }
}
