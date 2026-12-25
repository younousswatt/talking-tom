import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class TalkingService {
  TalkingService();

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  Future<bool> requestPermission() {
    return _recorder.hasPermission(request: true);
  }

  Future<String?> startRecording() async {
    if (!await _recorder.hasPermission(request: true)) {
      return null;
    }

    final directory = await getTemporaryDirectory();
    final path =
        '${directory.path}${Platform.pathSeparator}pip_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        numChannels: 1,
        autoGain: true,
      ),
      path: path,
    );
    return path;
  }

  Future<String?> stopRecording() {
    return _recorder.stop();
  }

  Future<void> playFunnyVoice(
    String path,
    void Function(bool isPlaying) onPlaybackChanged,
  ) async {
    await _player.stop();
    await _player.setPlaybackRate(1.35);
    await _player.setSourceDeviceFile(path);
    await _player.resume();
    onPlaybackChanged(true);
    _player.onPlayerComplete.first.then((_) {
      onPlaybackChanged(false);
    });
  }

  Future<void> dispose() async {
    await _player.dispose();
    await _recorder.dispose();
  }
}
