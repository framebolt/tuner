library audio_service;

import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:record/record.dart';
import 'package:just_audio/just_audio.dart';
import 'package:permission_handler/permission_handler.dart';

/// Audio stream configuration
class AudioConfig {
  final int sampleRate;
  final int bitDepth;
  final int channels;
  final int bufferSize; // Frames per callback

  const AudioConfig({
    this.sampleRate = 44100,
    this.bitDepth = 16,
    this.channels = 1,
    this.bufferSize = 1024,
  });
}

/// Service for microphone capture and reference tone playback
class AudioService {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  final AudioConfig _config;
  StreamController<Float32List>? _streamController;
  bool _isRecording = false;
  bool _isPlayingTone = false;

  AudioService({AudioConfig? config}) : _config = config ?? const AudioConfig();

  /// Initialize audio service, request permissions
  Future<bool> initialize() async {
    // Request microphone permission
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      return false;
    }
    return true;
  }

  /// Start microphone stream
  Future<void> startRecording(void Function(Float32List) onData) async {
    if (_isRecording) return;

    _streamController = StreamController<Float32List>.broadcast();
    _streamController!.stream.listen(onData);

    try {
      final stream = await _recorder.startStream(
        RecordConfig(
          encoder: AudioEncoder.wav, // WAV container with PCM
          sampleRate: _config.sampleRate,
          bitRate: _config.sampleRate * _config.bitDepth * _config.channels,
          numChannels: _config.channels,
        ),
      );

      _isRecording = true;

      // Convert stream to Float32List chunks
      await for (final chunk in stream) {
        if (!_isRecording) break;
        if (_isPlayingTone) continue; // Pause while playing reference tone

        // Convert Int16 bytes to Float32List (-1.0 to 1.0)
        final floatBuffer = _convertToFloat32(chunk);
        _streamController?.add(floatBuffer);
      }
    } catch (e) {
      _isRecording = false;
      _streamController?.close();
      _streamController = null;
      rethrow;
    }
  }

  /// Stop microphone stream
  Future<void> stopRecording() async {
    if (!_isRecording) return;

    _isRecording = false;
    await _recorder.stop();
    await _streamController?.close();
    _streamController = null;
  }

  /// Play a reference tone (sine wave)
  Future<void> playTone(double frequency, {double duration = 2.0, double volume = 0.5}) async {
    if (_isPlayingTone) return;

    _isPlayingTone = true;
    await _recorder.stop(); // Pause recording while playing

    try {
      // Generate sine wave audio
      final bytes = _generateSineWave(frequency, duration, volume);
      await _player.setAudioSource(ByteAudioSource(bytes));
      await _player.play();
      await Future.delayed(Duration(milliseconds: (duration * 1000).round()));
    } finally {
      await _player.stop();
      _isPlayingTone = false;
      if (_isRecording) {
        await _recorder.startStream(
          RecordConfig(
            encoder: AudioEncoder.wav,
            sampleRate: _config.sampleRate,
            bitRate: _config.sampleRate * _config.bitDepth * _config.channels,
            numChannels: _config.channels,
          ),
        );
      }
    }
  }

  /// Stop any playing tone
  Future<void> stopTone() async {
    await _player.stop();
    _isPlayingTone = false;
  }

  /// Convert Int16 bytes to Float32List normalized to [-1, 1]
  Float32List _convertToFloat32(Uint8List bytes) {
    final int16Buffer = Int16List.view(bytes.buffer);
    final floatBuffer = Float32List(int16Buffer.length);
    for (int i = 0; i < int16Buffer.length; i++) {
      floatBuffer[i] = int16Buffer[i] / 32768.0;
    }
    return floatBuffer;
  }

  /// Generate sine wave as WAV bytes
  Uint8List _generateSineWave(double frequency, double duration, double volume) {
    final sampleRate = _config.sampleRate;
    final numSamples = (sampleRate * duration).round();
    final int16Buffer = Int16List(numSamples);

    for (int i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final sample = math.sin(2 * math.pi * frequency * t) * volume;
      int16Buffer[i] = (sample * 32767).round().clamp(-32768, 32767);
    }

    // Create WAV header
    final dataSize = int16Buffer.lengthInBytes;
    final header = Uint8List(44);
    final headerView = ByteData.view(header.buffer);

    // RIFF header
    headerView.setUint8(0, 0x52); // 'R'
    headerView.setUint8(1, 0x49); // 'I'
    headerView.setUint8(2, 0x46); // 'F'
    headerView.setUint8(3, 0x46); // 'F'
    headerView.setUint32(4, 36 + dataSize, Endian.little); // File size - 8
    headerView.setUint8(8, 0x57); // 'W'
    headerView.setUint8(9, 0x41); // 'A'
    headerView.setUint8(10, 0x56); // 'V'
    headerView.setUint8(11, 0x45); // 'E'

    // fmt chunk
    headerView.setUint8(12, 0x66); // 'f'
    headerView.setUint8(13, 0x6d); // 'm'
    headerView.setUint8(14, 0x74); // 't'
    headerView.setUint8(15, 0x20); // ' '
    headerView.setUint32(16, 16, Endian.little); // Chunk size
    headerView.setUint16(20, 1, Endian.little); // Audio format (PCM)
    headerView.setUint16(22, _config.channels, Endian.little); // Channels
    headerView.setUint32(24, sampleRate, Endian.little); // Sample rate
    headerView.setUint32(28, sampleRate * _config.channels * 2, Endian.little); // Byte rate
    headerView.setUint16(32, _config.channels * 2, Endian.little); // Block align
    headerView.setUint16(34, 16, Endian.little); // Bits per sample

    // data chunk
    headerView.setUint8(36, 0x64); // 'd'
    headerView.setUint8(37, 0x61); // 'a'
    headerView.setUint8(38, 0x74); // 't'
    headerView.setUint8(39, 0x61); // 'a'
    headerView.setUint32(40, dataSize, Endian.little); // Data size

    // Combine header and data
    final wav = Uint8List(44 + dataSize);
    wav.setRange(0, 44, header);
    wav.setRange(44, wav.length, int16Buffer.buffer.asUint8List());

    return wav;
  }

  /// Dispose resources
  Future<void> dispose() async {
    await stopRecording();
    await _player.dispose();
    await _recorder.dispose();
  }

  bool get isRecording => _isRecording;
  bool get isPlayingTone => _isPlayingTone;
}

/// Audio source from bytes
class ByteAudioSource extends StreamAudioSource {
  final Uint8List bytes;

  ByteAudioSource(this.bytes);

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    final length = bytes.length;
    final startByte = start ?? 0;
    final endByte = end ?? length - 1;

    return StreamAudioResponse(
      sourceLength: length,
      contentLength: endByte - startByte + 1,
      offset: startByte,
      stream: Stream.value(bytes.sublist(startByte, endByte + 1)),
      contentType: 'audio/wav',
    );
  }
}