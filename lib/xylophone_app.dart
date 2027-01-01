import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'xylophone_board.dart';

class XylophoneApp extends StatelessWidget {
  const XylophoneApp({super.key, required this.onNotePressed});

  final ValueChanged<int> onNotePressed;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Xilofone',
      debugShowCheckedModeBanner: false,
      home: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: const Color(0xFF1C1438),
          body: SafeArea(
            minimum: const EdgeInsets.all(20),
            child: XylophoneBoard(onNotePressed: onNotePressed),
          ),
        ),
      ),
    );
  }
}
