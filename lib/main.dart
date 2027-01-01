import 'package:material_ui/material_ui.dart';

import 'note_player.dart';
import 'xylophone_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final player = NotePlayer(noteCount: sevenColors.length);
  runApp(XylophoneApp(onNotePressed: player.play));
}
