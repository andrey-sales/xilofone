import 'package:audioplayers/audioplayers.dart';

class NotePlayer {
  final List<AudioPlayer> _players = [];

  Future<void> load(int noteCount) async {
    for (var note = 1; note <= noteCount; note++) {
      final player = AudioPlayer();
      await player.setPlayerMode(PlayerMode.lowLatency);
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(AssetSource('note$note.wav'));
      _players.add(player);
    }
  }

  Future<void> play(int note) async {
    final player = _players[note - 1];
    await player.stop();
    await player.resume();
  }
}
