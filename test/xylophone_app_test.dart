import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:xilofone/note.dart';
import 'package:xilofone/xylophone_app.dart';
import 'package:xilofone/xylophone_bar.dart';

void main() {
  late List<int> played;

  Future<void> openApp(WidgetTester tester, [Size? size]) async {
    if (size != null) {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      addTearDown(tester.view.reset);
    }
    played = [];
    await tester.pumpWidget(XylophoneApp(onNotePressed: played.add));
    await tester.pump();
  }

  Offset barCenter(WidgetTester tester, int number) =>
      tester.getCenter(find.byType(XylophoneBar).at(number - 1));

  const portrait = Size(375, 812);
  const landscape = Size(1280, 720);

  for (final size in const [
    portrait,
    landscape,
    Size(320, 480),
    Size(667, 320),
  ]) {
    testWidgets('cada tecla toca a sua nota em $size', (tester) async {
      await openApp(tester, size);
      for (var number = 1; number <= 7; number++) {
        await tester.tapAt(barCenter(tester, number));
      }
      expect(played, [1, 2, 3, 4, 5, 6, 7]);
      await tester.pumpAndSettle();
    });
  }

  testWidgets('a nota toca assim que o dedo encosta', (tester) async {
    await openApp(tester);
    final gesture = await tester.startGesture(barCenter(tester, 3));
    expect(played, [3]);
    await gesture.up();
    expect(played, [3]);
    await tester.pumpAndSettle();
  });

  testWidgets('deslizar o dedo toca as notas em sequência', (tester) async {
    await openApp(tester, landscape);
    final gesture = await tester.startGesture(barCenter(tester, 1));
    for (var number = 2; number <= 7; number++) {
      await gesture.moveTo(barCenter(tester, number));
      await gesture.moveBy(const Offset(1, 0));
    }
    await gesture.moveTo(barCenter(tester, 6));
    await gesture.up();
    expect(played, [1, 2, 3, 4, 5, 6, 7, 6]);
    await tester.pumpAndSettle();
  });

  testWidgets('um deslize rápido não pula as teclas do caminho', (
    tester,
  ) async {
    await openApp(tester, landscape);
    final gesture = await tester.startGesture(barCenter(tester, 7));
    await gesture.moveTo(barCenter(tester, 4));
    await gesture.moveTo(barCenter(tester, 1));
    await gesture.up();
    expect(played, [7, 6, 5, 4, 3, 2, 1]);
    await tester.pumpAndSettle();
  });

  testWidgets('dois dedos tocam duas notas ao mesmo tempo', (tester) async {
    await openApp(tester);
    final first = await tester.startGesture(barCenter(tester, 1), pointer: 1);
    final second = await tester.startGesture(barCenter(tester, 5), pointer: 2);
    expect(played, [1, 5]);
    await first.up();
    await second.up();
    await tester.pumpAndSettle();
  });

  testWidgets('as teclas ficam de pé na horizontal e deitadas na vertical', (
    tester,
  ) async {
    await openApp(tester, landscape);
    final bars = find.byType(XylophoneBar);
    expect(barCenter(tester, 7).dx, greaterThan(barCenter(tester, 1).dx));
    expect(tester.widget<XylophoneBar>(bars.first).direction, Axis.vertical);

    await openApp(tester, portrait);
    expect(barCenter(tester, 7).dy, greaterThan(barCenter(tester, 1).dy));
    expect(tester.widget<XylophoneBar>(bars.first).direction, Axis.horizontal);
  });

  testWidgets('o teclado toca as notas por número e por letra', (tester) async {
    await openApp(tester);
    for (var option = 0; option < 3; option++) {
      played.clear();
      for (final note in notes) {
        await tester.sendKeyEvent(note.shortcuts[option]);
      }
      expect(played, [1, 2, 3, 4, 5, 6, 7]);
    }
    await tester.pumpAndSettle();
  });

  testWidgets('segurar a tecla ou usar Ctrl não repete a nota', (tester) async {
    await openApp(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyA);
    expect(played, [1]);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    expect(played, [1]);
    await tester.pumpAndSettle();
  });

  testWidgets('leitores de tela encontram e tocam as notas', (tester) async {
    final semantics = tester.ensureSemantics();
    await openApp(tester);
    for (final note in notes) {
      tester.semantics.tap(find.semantics.byLabel('Nota ${note.name}'));
    }
    expect(played, [1, 2, 3, 4, 5, 6, 7]);
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  testWidgets(
    'mostra os atalhos só onde há teclado físico',
    (tester) async {
      await openApp(tester);
      final onDesktop = defaultTargetPlatform == TargetPlatform.macOS;
      expect(find.text('A'), onDesktop ? findsOneWidget : findsNothing);
      expect(find.text('Dó'), findsOneWidget);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('os sons das sete notas estão no pacote', (tester) async {
    for (final note in notes) {
      final data = await rootBundle.load('assets/note${note.number}.wav');
      expect(data.lengthInBytes, greaterThan(0));
    }
  });
}
