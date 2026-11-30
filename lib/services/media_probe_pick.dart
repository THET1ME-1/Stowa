import '../core/platform.dart' show isDesktop;
import 'media_probe.dart';
import 'media_probe_ffmpeg.dart';

/// Разбор своих роликов на этой платформе: на телефоне — канал `stowa/media`, на компьютере —
/// ffprobe и ffmpeg системы.
MediaProbe platformMediaProbe() => isDesktop ? const FfmpegMediaProbe() : const ChannelMediaProbe();
