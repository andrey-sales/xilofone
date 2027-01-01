import 'package:audioplayers/audioplayers.dart';

class NotePlayer {
  NotePlayer({required int noteCount})
    : _notes = [for (var note = 1; note <= noteCount; note++) _Note(note)];

  final List<_Note> _notes;

  Future<void> play(int note) => _notes[note - 1].play();
}

class _Note {
  _Note(int number) {
    _enqueue(() => _load(number));
  }

  final _player = AudioPlayer();
  Future<void> _pending = Future.value();

  Future<void> play() => _enqueue(() async {
    await _player.stop();
    await _player.resume();
  });

  Future<void> _load(int number) async {
    await _player.setPlayerMode(PlayerMode.lowLatency);
    await _player.setReleaseMode(ReleaseMode.stop);
    await _player.setSource(AssetSource('note$number.wav'));
  }

  Future<void> _enqueue(Future<void> Function() action) {
    final result = _pending.then((_) => action());
    _pending = result.catchError((_) {});
    return result;
  }
}
