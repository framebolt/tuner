library note;

import 'dart:math';

/// Represents a musical note with its frequency and metadata.
class Note {
  final String name;
  final double frequency;
  final int midiNumber;
  final int octave;

  const Note({
    required this.name,
    required this.frequency,
    required this.midiNumber,
    required this.octave,
  });

  /// Creates a note from a MIDI note number (A4 = 69 = 440 Hz).
  static Note fromMidi(int midiNumber, {double a4Frequency = 440.0}) {
    final frequency = a4Frequency * pow(2, (midiNumber - 69) / 12);
    final octave = (midiNumber / 12).floor() - 1;
    final noteNames = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];
    final name = '${noteNames[midiNumber % 12]}$octave';
    return Note(
      name: name,
      frequency: frequency,
      midiNumber: midiNumber,
      octave: octave,
    );
  }

  /// Calculates cents difference between this note and a target frequency.
  /// Positive = sharp, negative = flat.
  double centsTo(double targetFrequency) {
    return 1200 * (log(targetFrequency / frequency) / ln2);
  }

  @override
  String toString() => '$name (${frequency.toStringAsFixed(2)} Hz)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Note && runtimeType == other.runtimeType && midiNumber == other.midiNumber;

  @override
  int get hashCode => midiNumber.hashCode;
}

/// Calculates the frequency for a given MIDI note number with custom A4.
double frequencyForMidi(int midiNumber, {double a4Frequency = 440.0}) {
  return a4Frequency * pow(2, (midiNumber - 69) / 12);
}

/// Finds the nearest note to a given frequency.
Note nearestNote(double frequency, {double a4Frequency = 440.0}) {
  final midiFloat = 69 + 12 * (log(frequency / a4Frequency) / ln2);
  final midiNumber = midiFloat.round();
  return Note.fromMidi(midiNumber.clamp(0, 127), a4Frequency: a4Frequency);
}

/// Calculates cents difference between detected and target frequency.
/// Positive = sharp, negative = flat.
double calculateCents(double detected, double target) {
  if (detected <= 0 || target <= 0) return 0;
  return 1200 * (log(detected / target) / ln2);
}

// Math constants
const double ln2 = 0.6931471805599453;