library flute_screen;

import 'package:flutter/material.dart';
import 'package:tuner_app/l10n/app_localizations.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'dart:typed_data';
import '../audio/audio_service.dart';
import '../data/flute_notes.dart';
import '../data/note.dart';
import '../pitch/yin.dart';
import '../utils/settings.dart';
import '../widgets/flute_fingering.dart';
import '../widgets/tuning_needle.dart';

class FluteScreen extends StatefulWidget {
  final AppSettings settings;

  const FluteScreen({super.key, required this.settings});

  @override
  State<FluteScreen> createState() => _FluteScreenState();
}

class _FluteScreenState extends State<FluteScreen> with WidgetsBindingObserver {
  final AudioService _audioService = AudioService();
  final YinDetector _detector = YinDetector(
    sampleRate: 44100,
    bufferSize: 4096,
    minFrequency: BansuriNotes.minFrequency,
    maxFrequency: BansuriNotes.maxFrequency,
    threshold: PitchConfig.flute.threshold,
  );
  final PitchSmoother _smoother = PitchSmoother(
    windowSize: PitchConfig.flute.smoothingWindow,
    minConfidence: PitchConfig.flute.minConfidence,
  );

  bool _isListening = false;
  double _detectedFrequency = 0;
  double _smoothedFrequency = 0;
  double _cents = 0;
  double _confidence = 0;
  FluteNote? _currentNote;
  FluteNote? _targetNote;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeAudio();
    _keepScreenOn();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _audioService.dispose();
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      _stopListening();
    } else if (state == AppLifecycleState.resumed) {
      _startListening();
    }
  }

  Future<void> _initializeAudio() async {
    final initialized = await _audioService.initialize();
    if (!initialized) {
      setState(() => _errorMessage = 'Microphone permission denied');
      return;
    }
    _startListening();
  }

  Future<void> _startListening() async {
    if (_isListening) return;
    try {
      await _audioService.startRecording(_onAudioData);
      setState(() => _isListening = true);
    } catch (e) {
      setState(() => _errorMessage = 'Failed to start microphone: $e');
    }
  }

  Future<void> _stopListening() async {
    if (!_isListening) return;
    await _audioService.stopRecording();
    setState(() => _isListening = false);
  }

  void _onAudioData(Float32List buffer) {
    final result = _detector.detect(buffer);

    if (result.isValid) {
      final smoothed = _smoother.add(result);
      if (smoothed != null) {
        _detectedFrequency = result.frequency;
        _smoothedFrequency = smoothed;
        _confidence = result.confidence;

        // Find nearest flute note
        _targetNote = BansuriNotes.nearestNote(_smoothedFrequency, a4Frequency: widget.settings.a4Frequency);
        _currentNote = _findCurrentNote(_smoothedFrequency);
        _cents = calculateCents(_smoothedFrequency, _targetNote!.note.frequency);

        if (mounted) {
          setState(() {});
        }
      }
    }
  }

  FluteNote _findCurrentNote(double frequency) {
    // Find which note the player is closest to
    FluteNote nearest = BansuriNotes.notes.first;
    double minDiff = double.infinity;

    for (final note in BansuriNotes.allNotes) {
      final targetFreq = frequencyForMidi(note.note.midiNumber, a4Frequency: widget.settings.a4Frequency);
      final diff = (frequency - targetFreq).abs();
      if (diff < minDiff) {
        minDiff = diff;
        nearest = note;
      }
    }
    return nearest;
  }

  Future<void> _playReferenceTone(FluteNote note) async {
    await _audioService.playTone(note.note.frequency);
  }

  void _keepScreenOn() {
    if (widget.settings.keepScreenOn) {
      WakelockPlus.enable();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.fluteMode),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showFluteInfo,
            tooltip: 'Flute Info',
          ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.mic_off, size: 64, color: theme.colorScheme.error),
              const SizedBox(height: 16),
              Text(_errorMessage!, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  setState(() => _errorMessage = null);
                  _initializeAudio();
                },
                icon: const Icon(Icons.refresh),
                label: Text(l10n.grantPermission),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Flute info
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.music_video, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.fluteInfo,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Fingering chart
          FluteFingeringChart(
            currentNote: _currentNote,
            targetNote: _targetNote,
          ),

          const SizedBox(height: 24),

          // Tuning needle
          TuningNeedle(
            cents: _cents,
            inTuneRange: PitchConfig.flute.inTuneCents,
            showCentsValue: widget.settings.showCents,
            width: MediaQuery.of(context).size.width - 32,
          ),

          const SizedBox(height: 16),

          // Status text
          _buildStatusText(context),

          const SizedBox(height: 24),

          // Reference tones for each note
          _buildReferenceToneButtons(context),

          const SizedBox(height: 24),

          // Frequency display
          if (_detectedFrequency > 0) ...[
            Text(
              'Detected: ${_detectedFrequency.toStringAsFixed(1)} Hz',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            if (_smoothedFrequency > 0)
              Text(
                'Smoothed: ${_smoothedFrequency.toStringAsFixed(1)} Hz (conf: ${(_confidence * 100).toStringAsFixed(0)}%)',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusText(BuildContext context) {
    final theme = Theme.of(context);

    if (_cents == 0 && _detectedFrequency == 0) {
      return Text(
        'Play a note...',
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
        ),
      );
    }

    String text;
    Color color;
    IconData icon;

    if (_cents.abs() <= PitchConfig.flute.inTuneCents) {
      text = '✓ In Tune';
      color = Colors.green;
      icon = Icons.check_circle;
    } else if (_cents < 0) {
      text = '♭ Flat by ${_cents.abs().toStringAsFixed(1)} cents';
      color = Colors.blue;
      icon = Icons.keyboard_arrow_down;
    } else {
      text = '♯ Sharp by ${_cents.toStringAsFixed(1)} cents';
      color = Colors.red;
      icon = Icons.keyboard_arrow_up;
    }

    // Add breath guidance for flute
    String guidance = '';
    if (_cents.abs() > PitchConfig.flute.inTuneCents) {
      if (_cents < 0) {
        guidance = ' (blow harder / roll in)';
      } else {
        guidance = ' (blow softer / roll out)';
      }
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text + guidance,
                style: theme.textTheme.titleLarge?.copyWith(color: color, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        if (_targetNote != null) ...[
          const SizedBox(height: 8),
          Text(
            'Target: ${_targetNote!.swara} (${_targetNote!.westernName}) - ${_targetNote!.note.frequency.toStringAsFixed(1)} Hz',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _buildReferenceToneButtons(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Reference Tones', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: BansuriNotes.allNotes.map((note) {
            return OutlinedButton.icon(
              onPressed: () => _playReferenceTone(note),
              icon: const Icon(Icons.volume_up, size: 16),
              label: Text('${note.swara} (${note.westernName})'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  void _showFluteInfo() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.fluteInfo),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('C Medium Bansuri (Sa = C5)'),
              const SizedBox(height: 12),
              ...BansuriNotes.notes.map((note) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text('${note.holesClosed} holes: ${note.swara} (${note.westernName}) - ${note.note.frequency.toStringAsFixed(1)} Hz'),
                  )),
              const SizedBox(height: 8),
              Text('Shuddha Ma (F5): Half-close top hole'),
              const SizedBox(height: 16),
              Text('Holes counted from blowing end (top).'),
              Text('In-tune range: ±${PitchConfig.flute.inTuneCents.toStringAsFixed(0)} cents.'),
              Text('Adjust breath pressure and rolling angle to correct pitch.'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.settings)),
        ],
      ),
    );
  }
}