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

class XylophoneApp extends StatelessWidget {
  const XylophoneApp({super.key, required this.onNotePressed});

  final ValueChanged<int> onNotePressed;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Xilofone',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, color) in sevenColors.indexed)
                XylophoneKey(
                  color: color,
                  note: index + 1,
                  onPressed: () => onNotePressed(index + 1),
                ),
            ],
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
    required this.onPressed,
  });

  final Color color;
  final int note;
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
          child: const SizedBox.shrink(),
        ),
      ),
    );
  }
}
