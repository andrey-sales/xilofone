import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xilofone/xylophone_app.dart';

void main() {
  testWidgets('cada tecla toca a nota correspondente', (tester) async {
    final notes = <int>[];
    await tester.pumpWidget(XylophoneApp(onNotePressed: notes.add));

    final keys = find.byType(XylophoneKey);
    expect(keys, findsNWidgets(7));
    for (var i = 0; i < 7; i++) {
      await tester.tap(keys.at(i));
    }

    expect(notes, [1, 2, 3, 4, 5, 6, 7]);
  });

  testWidgets('o teclado toca as notas por número e por letra', (tester) async {
    final notes = <int>[];
    await tester.pumpWidget(XylophoneApp(onNotePressed: notes.add));
    await tester.pump();

    for (var option = 0; option < 3; option++) {
      notes.clear();
      for (final keys in noteShortcuts) {
        await tester.sendKeyEvent(keys[option]);
      }
      expect(notes, [1, 2, 3, 4, 5, 6, 7]);
    }
  });

  testWidgets('segurar a tecla ou usar Ctrl não repete a nota', (tester) async {
    final notes = <int>[];
    await tester.pumpWidget(XylophoneApp(onNotePressed: notes.add));
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyA);
    expect(notes, [1]);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    expect(notes, [1]);
  });

  testWidgets(
    'mostra os atalhos só onde há teclado físico',
    (tester) async {
      await tester.pumpWidget(XylophoneApp(onNotePressed: (_) {}));
      final onDesktop = defaultTargetPlatform == TargetPlatform.macOS;
      expect(find.text('1  A'), onDesktop ? findsOneWidget : findsNothing);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('as teclas dividem a altura da tela igualmente', (tester) async {
    await tester.pumpWidget(XylophoneApp(onNotePressed: (_) {}));

    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    for (final key in tester.widgetList(find.byType(XylophoneKey))) {
      final size = tester.getSize(find.byWidget(key));
      expect(size.width, screen.width);
      expect(size.height, closeTo(screen.height / 7, 0.01));
    }
  });

  testWidgets('os sons das sete notas estão no pacote', (tester) async {
    for (var note = 1; note <= 7; note++) {
      final data = await rootBundle.load('assets/note$note.wav');
      expect(data.lengthInBytes, greaterThan(0));
    }
  });
}
