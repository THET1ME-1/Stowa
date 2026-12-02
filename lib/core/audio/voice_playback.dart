import 'dart:async';
import 'dart:io';

import 'package:just_audio/just_audio.dart';

import '../../services/media_probe_ffmpeg.dart' show videoInfoFromProbe;
import '../platform.dart';
import '../system_tools.dart';
import 'file_url.dart' if (dart.library.js_interop) 'file_url_web.dart';

/// Проигрыватель одной записи: на телефоне и в браузере — just_audio, на компьютере —
/// ffmpeg и pacat системы (у just_audio нет Linux-части).
abstract class VoicePlayback {
  factory VoicePlayback() => isDesktop ? ProcessVoicePlayback() : _JustAudioPlayback();

  /// Играет ли сейчас. Доиграла до конца — false, и позиция снова в начале.
  Stream<bool> get playing;
  Stream<Duration> get position;

  /// Открыть файл; длина или null, если файл не читается.
  Future<Duration?> open(String path);
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration to);
  Future<void> setSpeed(double speed);
  Future<void> dispose();
}

class _JustAudioPlayback implements VoicePlayback {
  final _player = AudioPlayer();

  /// В браузере файл идёт в плеер ссылкой: `setFilePath` дал бы `file://`, а такие
  /// адреса страница не грузит, и голосовые на сайте молчали.
  FileUrl? _link;

  @override
  Stream<bool> get playing => _player.playerStateStream.map((state) {
    final ended = state.processingState == ProcessingState.completed;
    if (ended) {
      _player.pause();
      _player.seek(Duration.zero);
    }
    return state.playing && !ended;
  });

  @override
  Stream<Duration> get position => _player.positionStream;

  @override
  Future<Duration?> open(String path) async {
    if (!isWeb) return _player.setFilePath(path);
    final link = _link = await openFileUrl(path);
    if (link == null) return null;
    return _player.setUrl(link.url);
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration to) => _player.seek(to);

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> dispose() async {
    await _player.dispose();
    _link?.release();
  }
}

/// Компьютер: ffmpeg раскодирует запись любого вида (m4a телефона, webm сайта) с нужного
/// места и с нужной скоростью, pacat отдаёт звук системе (PulseAudio или PipeWire). Пауза,
/// перемотка и скорость — тот же разбор заново с новой точки: голосовые короткие, и ffmpeg
/// начинает играть за десятки миллисекунд. Позицию считают часы, а не звук.
class ProcessVoicePlayback implements VoicePlayback {
  /// [tool] — где взять программу; тесты подставляют pacat, пишущий в файл, а не в колонки.
  ProcessVoicePlayback({this.tool = systemTool});

  final String? Function(String name) tool;
  final _playing = StreamController<bool>.broadcast();
  final _position = StreamController<Duration>.broadcast();
  String? _path;
  Duration _length = Duration.zero;
  Duration _from = Duration.zero;
  double _speed = 1;
  final _clock = Stopwatch();
  Process? _decoder;
  Process? _output;
  Timer? _tick;
  int _run = 0;

  Duration get _now {
    final played = _from + _clock.elapsed * _speed;
    return played > _length ? _length : played;
  }

  @override
  Stream<bool> get playing => _playing.stream;

  @override
  Stream<Duration> get position => _position.stream;

  @override
  Future<Duration?> open(String path) async {
    final ffprobe = tool('ffprobe');
    if (ffprobe == null || tool('ffmpeg') == null || tool('pacat') == null) return null;
    final result = await Process.run(ffprobe, ['-v', 'error', '-show_entries', 'format=duration', '-of', 'json', path]);
    final length = result.exitCode == 0 ? videoInfoFromProbe(result.stdout as String)?.length : null;
    if (length == null) return null;
    _path = path;
    _length = length;
    return length;
  }

  @override
  Future<void> play() async {
    final path = _path;
    if (path == null || _decoder != null) return;
    if (_from >= _length) _from = Duration.zero;
    final run = ++_run;
    // atempo держит высоту голоса на 1,5× и 2×, как скорость в плеере телефона
    final decoder = _decoder = await Process.start(tool('ffmpeg')!, [
      '-v', 'error',
      '-ss', (_from.inMilliseconds / 1000).toStringAsFixed(3),
      '-i', path,
      '-vn',
      '-filter:a', 'atempo=$_speed',
      '-f', 's16le', '-ac', '2', '-ar', '48000',
      '-',
    ]);
    final output = _output = await Process.start(tool('pacat')!, ['--raw', '--format=s16le', '--channels=2', '--rate=48000', '--client-name=Stowa', '--stream-name=voice']);
    unawaited(decoder.stdout.pipe(output.stdin).catchError((Object _) {}));
    unawaited(decoder.stderr.drain<void>());
    unawaited(output.stdout.drain<void>());
    unawaited(output.stderr.drain<void>());
    _clock
      ..reset()
      ..start();
    _playing.add(true);
    _tick = Timer.periodic(const Duration(milliseconds: 100), (_) => _position.add(_now));
    // доиграла сама: звук ушёл до конца, а не остановлен паузой
    unawaited(output.exitCode.then((_) {
      if (run != _run) return;
      _stopped();
      _from = Duration.zero;
      _position.add(Duration.zero);
    }));
  }

  void _stopped() {
    _tick?.cancel();
    _clock.stop();
    _decoder?.kill();
    _output?.kill();
    _decoder = null;
    _output = null;
    _playing.add(false);
  }

  @override
  Future<void> pause() async {
    if (_decoder == null) return;
    _from = _now;
    _run++;
    _stopped();
    _position.add(_from);
  }

  @override
  Future<void> seek(Duration to) async {
    final wasPlaying = _decoder != null;
    if (wasPlaying) await pause();
    _from = to < Duration.zero ? Duration.zero : (to > _length ? _length : to);
    _position.add(_from);
    if (wasPlaying) await play();
  }

  @override
  Future<void> setSpeed(double speed) async {
    final wasPlaying = _decoder != null;
    if (wasPlaying) await pause();
    _speed = speed;
    if (wasPlaying) await play();
  }

  @override
  Future<void> dispose() async {
    _run++;
    _tick?.cancel();
    _decoder?.kill();
    _output?.kill();
    await _playing.close();
    await _position.close();
  }
}
