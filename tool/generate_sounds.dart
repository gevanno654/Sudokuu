// Generates the short UI sounds used by the game as 16-bit mono PCM WAVs.
//
// Run: dart run tool/generate_sounds.dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const _sampleRate = 44100;
const _amplitude = 0.32;

void main() {
  final outDir = Directory('assets/sounds');
  outDir.createSync(recursive: true);

  _write('place', _tone(660, 30) + _tone(880, 30));
  _write('error', _tone(220, 180, buzz: true));
  _write(
    'win',
    _tone(523.25, 100) + _tone(659.25, 100) + _tone(783.99, 100) +
        _tone(1046.5, 100),
  );
  _write(
    'lose',
    _tone(440, 110) + _tone(349.23, 110) + _tone(293.66, 110) +
        _tone(220, 260),
  );

  stdout.writeln('Wrote ${outDir.path}/*.wav');
}

void _write(String name, List<int> samples) {
  final data = Int16List(samples.length);
  for (var i = 0; i < samples.length; i++) {
    data[i] = samples[i];
  }
  final bytes = BytesBuilder();
  bytes.add(_ascii('RIFF'));
  bytes.add(_u32(36 + data.length * 2));
  bytes.add(_ascii('WAVE'));
  bytes.add(_ascii('fmt '));
  bytes.add(_u32(16));
  bytes.add(_u16(1)); // PCM
  bytes.add(_u16(1)); // mono
  bytes.add(_u32(_sampleRate));
  bytes.add(_u32(_sampleRate * 2));
  bytes.add(_u16(2));
  bytes.add(_u16(16));
  bytes.add(_ascii('data'));
  bytes.add(_u32(data.length * 2));
  bytes.add(data.buffer.asUint8List());
  File('assets/sounds/$name.wav').writeAsBytesSync(bytes.takeBytes());
}

/// A sine burst with short fade-in/out so it never clicks.
List<int> _tone(double frequency, int milliseconds, {bool buzz = false}) {
  final count = (_sampleRate * milliseconds / 1000).round();
  final fade = math.max(1, count ~/ 8);
  final out = List<int>.filled(count, 0);
  for (var i = 0; i < count; i++) {
    final t = i / _sampleRate;
    var envelope = 1.0;
    if (i < fade) envelope = i / fade;
    if (i > count - fade) envelope = (count - i) / fade;
    var sample = math.sin(2 * math.pi * frequency * t);
    if (buzz) {
      sample = sample.sign * 0.7 + math.sin(2 * math.pi * frequency * 2 * t) * 0.3;
    }
    out[i] = (sample * envelope * _amplitude * 32767).round();
  }
  return out;
}

List<int> _ascii(String value) => value.codeUnits;

List<int> _u16(int value) => [value & 0xff, (value >> 8) & 0xff];

List<int> _u32(int value) => [
      value & 0xff,
      (value >> 8) & 0xff,
      (value >> 16) & 0xff,
      (value >> 24) & 0xff,
    ];
