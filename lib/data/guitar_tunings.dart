library guitar_tunings;

import 'note.dart';

/// Represents a guitar string with its target note.
class GuitarString {
  final int number; // 1 = thinnest (high E), 6 = thickest (low E)
  final Note targetNote;
  final String displayName;

  const GuitarString({
    required this.number,
    required this.targetNote,
    required this.displayName,
  });

  @override
  String toString() => 'String $number: ${targetNote.name}';
}

/// Represents a guitar tuning preset.
class GuitarTuning {
  final String id;
  final String name;
  final String description;
  final List<GuitarString> strings; // Ordered from string 6 (thickest) to string 1 (thinnest)

  const GuitarTuning({
    required this.id,
    required this.name,
    required this.description,
    required this.strings,
  });

  /// Get string by number (1-6)
  GuitarString? getString(int number) {
    try {
      return strings.firstWhere((s) => s.number == number);
    } catch (_) {
      return null;
    }
  }

  /// Get all target frequencies for auto-detection
  List<double> get targetFrequencies => strings.map((s) => s.targetNote.frequency).toList();

  /// Get all target notes for auto-detection
  List<Note> get targetNotes => strings.map((s) => s.targetNote).toList();
}

/// Standard guitar tunings (A4 = 440 Hz, equal temperament)
class GuitarTunings {
  static List<GuitarTuning> _presets = [];
  static bool _initialized = false;

  static void _initialize() {
    if (_initialized) return;
    _presets = [
      GuitarTuning(
        id: 'standard',
        name: 'Standard',
        description: 'E A D G B E',
        strings: [
          GuitarString(number: 6, targetNote: Note.fromMidi(40), displayName: 'E2'), // E2 = 82.41 Hz
          GuitarString(number: 5, targetNote: Note.fromMidi(45), displayName: 'A2'), // A2 = 110.00 Hz
          GuitarString(number: 4, targetNote: Note.fromMidi(50), displayName: 'D3'), // D3 = 146.83 Hz
          GuitarString(number: 3, targetNote: Note.fromMidi(55), displayName: 'G3'), // G3 = 196.00 Hz
          GuitarString(number: 2, targetNote: Note.fromMidi(59), displayName: 'B3'), // B3 = 246.94 Hz
          GuitarString(number: 1, targetNote: Note.fromMidi(64), displayName: 'E4'), // E4 = 329.63 Hz
        ],
      ),
      GuitarTuning(
        id: 'drop_d',
        name: 'Drop D',
        description: 'D A D G B E',
        strings: [
          GuitarString(number: 6, targetNote: Note.fromMidi(38), displayName: 'D2'), // D2 = 73.42 Hz
          GuitarString(number: 5, targetNote: Note.fromMidi(45), displayName: 'A2'), // A2 = 110.00 Hz
          GuitarString(number: 4, targetNote: Note.fromMidi(50), displayName: 'D3'), // D3 = 146.83 Hz
          GuitarString(number: 3, targetNote: Note.fromMidi(55), displayName: 'G3'), // G3 = 196.00 Hz
          GuitarString(number: 2, targetNote: Note.fromMidi(59), displayName: 'B3'), // B3 = 246.94 Hz
          GuitarString(number: 1, targetNote: Note.fromMidi(64), displayName: 'E4'), // E4 = 329.63 Hz
        ],
      ),
      GuitarTuning(
        id: 'half_step_down',
        name: 'Half Step Down',
        description: 'D# G# C# F# A# D#',
        strings: [
          GuitarString(number: 6, targetNote: Note.fromMidi(39), displayName: 'D#2'), // D#2 = 77.78 Hz
          GuitarString(number: 5, targetNote: Note.fromMidi(44), displayName: 'G#2'), // G#2 = 103.83 Hz
          GuitarString(number: 4, targetNote: Note.fromMidi(49), displayName: 'C#3'), // C#3 = 138.59 Hz
          GuitarString(number: 3, targetNote: Note.fromMidi(54), displayName: 'F#3'), // F#3 = 185.00 Hz
          GuitarString(number: 2, targetNote: Note.fromMidi(58), displayName: 'A#3'), // A#3 = 233.08 Hz
          GuitarString(number: 1, targetNote: Note.fromMidi(63), displayName: 'D#4'), // D#4 = 311.13 Hz
        ],
      ),
      GuitarTuning(
        id: 'full_step_down',
        name: 'Full Step Down',
        description: 'D G C F A D',
        strings: [
          GuitarString(number: 6, targetNote: Note.fromMidi(38), displayName: 'D2'), // D2 = 73.42 Hz
          GuitarString(number: 5, targetNote: Note.fromMidi(43), displayName: 'G2'), // G2 = 98.00 Hz
          GuitarString(number: 4, targetNote: Note.fromMidi(48), displayName: 'C3'), // C3 = 130.81 Hz
          GuitarString(number: 3, targetNote: Note.fromMidi(53), displayName: 'F3'), // F3 = 174.61 Hz
          GuitarString(number: 2, targetNote: Note.fromMidi(57), displayName: 'A3'), // A3 = 220.00 Hz
          GuitarString(number: 1, targetNote: Note.fromMidi(62), displayName: 'D4'), // D4 = 293.66 Hz
        ],
      ),
      GuitarTuning(
        id: 'open_g',
        name: 'Open G',
        description: 'D G D G B D',
        strings: [
          GuitarString(number: 6, targetNote: Note.fromMidi(38), displayName: 'D2'), // D2 = 73.42 Hz
          GuitarString(number: 5, targetNote: Note.fromMidi(43), displayName: 'G2'), // G2 = 98.00 Hz
          GuitarString(number: 4, targetNote: Note.fromMidi(50), displayName: 'D3'), // D3 = 146.83 Hz
          GuitarString(number: 3, targetNote: Note.fromMidi(55), displayName: 'G3'), // G3 = 196.00 Hz
          GuitarString(number: 2, targetNote: Note.fromMidi(59), displayName: 'B3'), // B3 = 246.94 Hz
          GuitarString(number: 1, targetNote: Note.fromMidi(62), displayName: 'D4'), // D4 = 293.66 Hz
        ],
      ),
      GuitarTuning(
        id: 'open_d',
        name: 'Open D',
        description: 'D A D F# A D',
        strings: [
          GuitarString(number: 6, targetNote: Note.fromMidi(38), displayName: 'D2'), // D2 = 73.42 Hz
          GuitarString(number: 5, targetNote: Note.fromMidi(45), displayName: 'A2'), // A2 = 110.00 Hz
          GuitarString(number: 4, targetNote: Note.fromMidi(50), displayName: 'D3'), // D3 = 146.83 Hz
          GuitarString(number: 3, targetNote: Note.fromMidi(54), displayName: 'F#3'), // F#3 = 185.00 Hz
          GuitarString(number: 2, targetNote: Note.fromMidi(57), displayName: 'A3'), // A3 = 220.00 Hz
          GuitarString(number: 1, targetNote: Note.fromMidi(62), displayName: 'D4'), // D4 = 293.66 Hz
        ],
      ),
      GuitarTuning(
        id: 'dadgad',
        name: 'DADGAD',
        description: 'D A D G A D',
        strings: [
          GuitarString(number: 6, targetNote: Note.fromMidi(38), displayName: 'D2'), // D2 = 73.42 Hz
          GuitarString(number: 5, targetNote: Note.fromMidi(45), displayName: 'A2'), // A2 = 110.00 Hz
          GuitarString(number: 4, targetNote: Note.fromMidi(50), displayName: 'D3'), // D3 = 146.83 Hz
          GuitarString(number: 3, targetNote: Note.fromMidi(55), displayName: 'G3'), // G3 = 196.00 Hz
          GuitarString(number: 2, targetNote: Note.fromMidi(57), displayName: 'A3'), // A3 = 220.00 Hz
          GuitarString(number: 1, targetNote: Note.fromMidi(62), displayName: 'D4'), // D4 = 293.66 Hz
        ],
      ),
    ];
    _initialized = true;
  }

  static List<GuitarTuning> get presets {
    _initialize();
    return _presets;
  }

  static GuitarTuning get defaultTuning {
    _initialize();
    return _presets.firstWhere((t) => t.id == 'standard');
  }

  static GuitarTuning? getById(String id) {
    _initialize();
    try {
      return _presets.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }
}