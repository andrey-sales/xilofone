import 'package:material_ui/material_ui.dart';

import 'note_player.dart';
import 'xylophone_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final player = NotePlayer();
  await player.load(sevenColors.length);
  runApp(XylophoneApp(onNotePressed: player.play));
}
