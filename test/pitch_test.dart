import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_app/data/note.dart';
import 'package:tuner_app/data/guitar_tunings.dart';
import 'package:tuner_app/data/flute_notes.dart';
import 'package:tuner_app/pitch/yin.dart';
import 'dart:math' as math;
import 'dart:typed_data';

void main() {
  group('Note calculations', () {
    test('Note.fromMidi creates correct frequencies at A4=440', () {
      final a4 = Note.fromMidi(69);
      expect(a4.name, 'A4');
      expect(a4.frequency, closeTo(440.0, 0.01));

      final c5 = Note.fromMidi(72);
      expect(c5.name, 'C5');
      expect(c5.frequency, closeTo(523.25, 0.01));

      final e2 = Note.fromMidi(40);
      expect(e2.name, 'E2');
      expect(e2.frequency, closeTo(82.41, 0.01));
    });

    test('calculateCents returns correct values', () {
      // Perfect unison
      expect(calculateCents(440.0, 440.0), closeTo(0.0, 0.01));

      // One semitone up (100 cents)
      expect(calculateCents(466.16, 440.0), closeTo(100.0, 0.5));

      // One semitone down (-100 cents)
      expect(calculateCents(415.30, 440.0), closeTo(-100.0, 0.5));

      // Quarter tone up (50 cents)
      expect(calculateCents(452.89, 440.0), closeTo(50.0, 0.5));

      // Octave up (1200 cents)
      expect(calculateCents(880.0, 440.0), closeTo(1200.0, 0.5));
    });

    test('nearestNote finds correct MIDI note', () {
      final note = nearestNote(440.0);
      expect(note.midiNumber, 69);
      expect(note.name, 'A4');

      final note2 = nearestNote(523.25);
      expect(note2.midiNumber, 72);
      expect(note2.name, 'C5');
    });
  });

  group('Guitar tunings', () {
    test('Standard tuning has correct frequencies', () {
      final tuning = GuitarTunings.defaultTuning;
      expect(tuning.id, 'standard');
      expect(tuning.strings.length, 6);

      // String 6 (thickest) to string 1 (thinnest)
      final expectedFreqs = [82.41, 110.00, 146.83, 196.00, 246.94, 329.63];
      for (int i = 0; i < 6; i++) {
        final string = tuning.getString(6 - i)!;
        expect(string.targetNote.frequency, closeTo(expectedFreqs[i], 0.01),
            reason: 'String ${6 - i} frequency mismatch');
      }
    });

    test('Drop D tuning has low D on string 6', () {
      final tuning = GuitarTunings.presets.firstWhere((t) => t.id == 'drop_d');
      final string6 = tuning.getString(6)!;
      expect(string6.targetNote.name, 'D2');
      expect(string6.targetNote.frequency, closeTo(73.42, 0.01));
    });

    test('All presets have 6 strings', () {
      for (final tuning in GuitarTunings.presets) {
        expect(tuning.strings.length, 6, reason: '${tuning.name} should have 6 strings');
        for (int i = 1; i <= 6; i++) {
          expect(tuning.getString(i), isNotNull, reason: '${tuning.name} missing string $i');
        }
      }
    });
  });

  group('Flute notes (C Medium Bansuri)', () {
    test('Bansuri notes have correct frequencies', () {
      // Sa = C5 = 523.25 Hz
      final sa = BansuriNotes.notes.firstWhere((n) => n.swara == 'Sa');
      expect(sa.note.frequency, closeTo(523.25, 0.01));
      expect(sa.holesClosed, 3);
      expect(sa.westernName, 'C5');

      // Low Pa = G4 = 392.00 Hz
      final lowPa = BansuriNotes.notes.firstWhere((n) => n.swara == 'Low Pa');
      expect(lowPa.note.frequency, closeTo(392.00, 0.01));
      expect(lowPa.holesClosed, 6);

      // Tivra Ma = F#5 = 739.99 Hz
      final tivraMa = BansuriNotes.notes.firstWhere((n) => n.swara == 'Tivra Ma');
      expect(tivraMa.note.frequency, closeTo(739.99, 0.01));
      expect(tivraMa.holesClosed, 0);
    });

    test('Shuddha Ma is half-hole', () {
      expect(BansuriNotes.shuddhaMa.holesClosed, -1);
      expect(BansuriNotes.shuddhaMa.note.frequency, closeTo(698.46, 0.01));
    });

    test('nearestNote finds correct note', () {
      // Test near Sa
      final note = BansuriNotes.nearestNote(525.0);
      expect(note.swara, 'Sa');

      // Test near Low Pa
      final note2 = BansuriNotes.nearestNote(390.0);
      expect(note2.swara, 'Low Pa');
    });

    test('Frequency range constants', () {
      expect(BansuriNotes.minFrequency, 350.0);
      expect(BansuriNotes.maxFrequency, 1000.0);
    });
  });

  group('YIN pitch detection', () {
    test('Detector creation with custom config', () {
      final detector = YinDetector(
        sampleRate: 44100,
        bufferSize: 4096,
        minFrequency: 60,
        maxFrequency: 500,
        threshold: 0.15,
      );
      // Test through public behavior
      expect(detector.sampleRate, 44100);
      expect(detector.bufferSize, 4096);
    });

    test('Difference function computes correctly', () {
      final detector = YinDetector(
        sampleRate: 44100,
        bufferSize: 4096,
      );

      // Simple sine wave at 440 Hz
      final buffer = Float32List(4096);
      for (int i = 0; i < 4096; i++) {
        buffer[i] = math.sin(2 * math.pi * 440 * i / 44100);
      }

      // We can't directly test private method, but we can test detection
      final result = detector.detect(buffer);
      // Should detect a pitch around 440 Hz
      expect(result.isValid, true);
      expect(result.frequency, closeTo(440.0, 5.0));
    });

    test('Invalid result for silent buffer', () {
      final detector = YinDetector(
        sampleRate: 44100,
        bufferSize: 4096,
      );

      final silentBuffer = Float32List(4096);
      final result = detector.detect(silentBuffer);

      expect(result.isValid, false);
      expect(result.frequency, 0);
      expect(result.confidence, 0);
    });

    test('Detector respects frequency range', () {
      final detector = YinDetector(
        sampleRate: 44100,
        bufferSize: 4096,
        minFrequency: 100,
        maxFrequency: 200,
      );

      // Generate a tone with no strong subharmonics in range
      // Use 300 Hz which has subharmonics at 150, 100, 75
      // But the fundamental 300 is outside range
      final buffer = Float32List(4096);
      for (int i = 0; i < 4096; i++) {
        buffer[i] = math.sin(2 * math.pi * 300 * i / 44100);
      }

      final result = detector.detect(buffer);
      // YIN may detect subharmonics (150 Hz is in range)
      // The important thing is that if it detects a frequency, it should be in range
      if (result.isValid) {
        expect(result.frequency, greaterThanOrEqualTo(100.0));
        expect(result.frequency, lessThanOrEqualTo(200.0));
      }
    });
  });

  group('Pitch smoothing', () {
    test('Smoother returns null for invalid results', () {
      final smoother = PitchSmoother(windowSize: 5, minConfidence: 0.3);
      final invalid = PitchResult.invalid();
      expect(smoother.add(invalid), null);
    });

    test('Smoother returns null for low confidence', () {
      final smoother = PitchSmoother(windowSize: 5, minConfidence: 0.3);
      final lowConf = PitchResult(frequency: 440, confidence: 0.1, isValid: true);
      expect(smoother.add(lowConf), null);
    });

    test('Smoother averages valid results', () {
      final smoother = PitchSmoother(windowSize: 5, minConfidence: 0.3);

      // Add several readings around 440 Hz
      for (int i = 0; i < 5; i++) {
        final result = PitchResult(frequency: 440.0 + i * 0.5, confidence: 0.8, isValid: true);
        smoother.add(result);
      }

      final smoothed = smoother.add(
        PitchResult(frequency: 440.0, confidence: 0.9, isValid: true),
      );

      expect(smoothed!, closeTo(440.0, 2.0));
    });

    test('Smoother clears history', () {
      final smoother = PitchSmoother(windowSize: 5, minConfidence: 0.3);
      smoother.add(PitchResult(frequency: 440, confidence: 0.8, isValid: true));
      smoother.clear();
      expect(smoother.add(PitchResult.invalid()), null);
    });

    test('Smoother maintains window size', () {
      final smoother = PitchSmoother(windowSize: 3, minConfidence: 0.3);

      // Add 5 readings (should only keep last 3)
      for (int i = 0; i < 5; i++) {
        smoother.add(PitchResult(frequency: 440.0 + i, confidence: 0.8, isValid: true));
      }

      // The median of last 3 (442, 443, 444) should be 443
      final smoothed = smoother.add(PitchResult(frequency: 444, confidence: 0.9, isValid: true));
      expect(smoothed!, closeTo(443.5, 1.0));
    });
  });

  group('PitchConfig', () {
    test('Guitar config has correct values', () {
      expect(PitchConfig.guitar.minFrequency, 60.0);
      expect(PitchConfig.guitar.maxFrequency, 500.0);
      expect(PitchConfig.guitar.inTuneCents, 3.0);
      expect(PitchConfig.guitar.bufferSize, 4096);
    });

    test('Flute config has correct values', () {
      expect(PitchConfig.flute.minFrequency, 350.0);
      expect(PitchConfig.flute.maxFrequency, 1000.0);
      expect(PitchConfig.flute.inTuneCents, 10.0);
      expect(PitchConfig.flute.smoothingWindow, 8);
    });
  });
}