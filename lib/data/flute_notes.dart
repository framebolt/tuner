library flute_notes;

import 'note.dart';

/// Represents a flute fingering position with its note information.
class FluteNote {
  final int holesClosed; // Number of holes closed from blowing end (0-6)
  final String swara; // Indian solfege name
  final String westernName; // Western note name
  final Note note;
  final String description;

  const FluteNote({
    required this.holesClosed,
    required this.swara,
    required this.westernName,
    required this.note,
    required this.description,
  });

  @override
  String toString() => '$swara ($westernName) - ${holesClosed} holes closed';
}

/// C Medium Bansuri (Sa = C5) note table
/// Based on the plan: holes counted from blowing end
class BansuriNotes {
  static List<FluteNote> _notes = [];
  static FluteNote? _shuddhaMa;
  static bool _initialized = false;

  static void _initialize() {
    if (_initialized) return;
    _notes = [
      FluteNote(
        holesClosed: 6,
        swara: 'Low Pa',
        westernName: 'G4',
        note: Note.fromMidi(67), // G4 = 392.00 Hz
        description: 'All 6 holes closed',
      ),
      FluteNote(
        holesClosed: 5,
        swara: 'Low Dha',
        westernName: 'A4',
        note: Note.fromMidi(69), // A4 = 440.00 Hz
        description: 'Top 5 holes closed',
      ),
      FluteNote(
        holesClosed: 4,
        swara: 'Low Ni',
        westernName: 'B4',
        note: Note.fromMidi(71), // B4 = 493.88 Hz
        description: 'Top 4 holes closed',
      ),
      FluteNote(
        holesClosed: 3,
        swara: 'Sa',
        westernName: 'C5',
        note: Note.fromMidi(72), // C5 = 523.25 Hz
        description: 'Top 3 holes closed',
      ),
      FluteNote(
        holesClosed: 2,
        swara: 'Re',
        westernName: 'D5',
        note: Note.fromMidi(74), // D5 = 587.33 Hz
        description: 'Top 2 holes closed',
      ),
      FluteNote(
        holesClosed: 1,
        swara: 'Ga',
        westernName: 'E5',
        note: Note.fromMidi(76), // E5 = 659.26 Hz
        description: 'Top 1 hole closed',
      ),
      FluteNote(
        holesClosed: 0,
        swara: 'Tivra Ma',
        westernName: 'F#5',
        note: Note.fromMidi(78), // F#5 = 739.99 Hz
        description: 'No holes closed',
      ),
    ];

    _shuddhaMa = FluteNote(
      holesClosed: -1, // Special value for half-hole
      swara: 'Shuddha Ma',
      westernName: 'F5',
      note: Note.fromMidi(77), // F5 = 698.46 Hz
      description: 'Half-close top hole',
    );
    _initialized = true;
  }

  /// All notes for C medium bansuri (Sa = C5 = 523.25 Hz)
  static List<FluteNote> get notes {
    _initialize();
    return _notes;
  }

  /// Shuddha Ma (F5, 698.46 Hz) - played by half-closing the top hole
  static FluteNote get shuddhaMa {
    _initialize();
    return _shuddhaMa!;
  }

  /// Get all notes including shuddha Ma
  static List<FluteNote> get allNotes => [...notes, shuddhaMa];

  /// Get note by holes closed
  static FluteNote? getByHolesClosed(int holesClosed) {
    _initialize();
    try {
      return _notes.firstWhere((n) => n.holesClosed == holesClosed);
    } catch (_) {
      if (holesClosed == -1) return shuddhaMa;
      return null;
    }
  }

  /// Find nearest note to a frequency (for auto-detection)
  static FluteNote nearestNote(double frequency, {double a4Frequency = 440.0}) {
    _initialize();
    FluteNote nearest = _notes.first;
    double minDiff = double.infinity;

    for (final note in allNotes) {
      final targetFreq = frequencyForMidi(note.note.midiNumber, a4Frequency: a4Frequency);
      final diff = (frequency - targetFreq).abs();
      if (diff < minDiff) {
        minDiff = diff;
        nearest = note;
      }
    }
    return nearest;
  }

  /// Frequency range for C medium bansuri (G4 to F#5)
  static const double minFrequency = 350.0; // Slightly below G4
  static const double maxFrequency = 1000.0; // Above F#5 for harmonics
}