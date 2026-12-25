import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../economy/providers/achievement_provider.dart';
import '../economy/providers/economy_provider.dart';
import '../pet/animations/pet_action.dart';
import '../pet/widgets/animated_pip.dart';
import 'services/talking_service.dart';

class TalkingPage extends ConsumerStatefulWidget {
  const TalkingPage({super.key});

  @override
  ConsumerState<TalkingPage> createState() => _TalkingPageState();
}

class _TalkingPageState extends ConsumerState<TalkingPage> {
  final TalkingService _service = TalkingService();
  Timer? _limitTimer;
  Timer? _mouthTimer;
  bool _recording = false;
  bool _playing = false;
  bool _permissionDenied = false;
  String? _recordingPath;
  double _talkAmplitude = 0;
  int _remainingSeconds = 8;
  bool _countedPlayback = false;

  @override
  void dispose() {
    _limitTimer?.cancel();
    _mouthTimer?.cancel();
    _service.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_recording) {
      await _stopRecording();
      return;
    }

    final granted = await _service.requestPermission();
    if (!granted) {
      setState(() => _permissionDenied = true);
      return;
    }

    setState(() {
      _permissionDenied = false;
      _recording = true;
      _remainingSeconds = 8;
      _recordingPath = null;
    });

    final path = await _service.startRecording();
    if (path == null) {
      setState(() => _recording = false);
      return;
    }

    _recordingPath = path;
    _limitTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _remainingSeconds -= 1);
      if (_remainingSeconds <= 0) {
        timer.cancel();
        _stopRecording();
      }
    });
  }

  Future<void> _stopRecording() async {
    _limitTimer?.cancel();
    final path = await _service.stopRecording();
    if (!mounted) return;
    setState(() => _recording = false);
    _recordingPath = path ?? _recordingPath;
    if (_recordingPath != null) {
      await _playRecording();
    }
  }

  Future<void> _playRecording() async {
    final path = _recordingPath;
    if (path == null) return;

    await _service.playFunnyVoice(path, (isPlaying) {
      if (!mounted) return;
      final completed = _playing && !isPlaying;
      setState(() => _playing = isPlaying);
      if (isPlaying) {
        _countedPlayback = false;
        _mouthTimer?.cancel();
        _mouthTimer = Timer.periodic(const Duration(milliseconds: 120), (_) {
          if (!mounted) return;
          setState(() {
            _talkAmplitude = _mouthTimer!.tick.isEven ? 0.35 : 0.9;
          });
        });
      } else {
        _mouthTimer?.cancel();
        setState(() => _talkAmplitude = 0);
        if (completed && !_countedPlayback) {
          _countedPlayback = true;
          ref.read(achievementProvider.notifier).increment('talk');
          ref.read(economyProvider.notifier).reward(8, 12);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Talk to Pip')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AnimatedPip(
                action: _recording || _playing
                    ? PetAction.talk
                    : PetAction.idle,
                talkAmplitude: _talkAmplitude,
              ),
            ),
            if (_permissionDenied)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                child: Column(
                  children: [
                    const Text(
                      'Microphone access is needed to record your voice.',
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: openAppSettings,
                      child: const Text('Open app settings'),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: FilledButton.icon(
                onPressed: _toggleRecording,
                icon: Icon(_recording ? Icons.stop : Icons.mic),
                label: Text(
                  _recording
                      ? 'Stop ($_remainingSeconds s)'
                      : _recordingPath == null
                          ? 'Start 8-second recording'
                          : 'Record again',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
