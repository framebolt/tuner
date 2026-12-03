library guitar_screen;

import 'package:flutter/material.dart';
import 'package:tuner_app/l10n/app_localizations.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'dart:typed_data';
import '../audio/audio_service.dart';
import '../data/guitar_tunings.dart';
import '../data/note.dart';
import '../pitch/yin.dart';
import '../utils/settings.dart';
import '../widgets/string_selector.dart';
import '../widgets/tuning_needle.dart';

class GuitarScreen extends StatefulWidget {
  final AppSettings settings;

  const GuitarScreen({super.key, required this.settings});

  @override
  State<GuitarScreen> createState() => _GuitarScreenState();
}

class _GuitarScreenState extends State<GuitarScreen> with WidgetsBindingObserver {
  final AudioService _audioService = AudioService();
  final YinDetector _detector = YinDetector(
    sampleRate: 44100,
    bufferSize: 4096,
    minFrequency: PitchConfig.guitar.minFrequency,
    maxFrequency: PitchConfig.guitar.maxFrequency,
    threshold: PitchConfig.guitar.threshold,
  );
  final PitchSmoother _smoother = PitchSmoother(
    windowSize: PitchConfig.guitar.smoothingWindow,
    minConfidence: PitchConfig.guitar.minConfidence,
  );

  GuitarTuning _currentTuning = GuitarTunings.defaultTuning;
  int _selectedString = 0; // 0 = auto
  bool _autoDetect = true;
  bool _isListening = false;
  double _detectedFrequency = 0;
  double _smoothedFrequency = 0;
  double _cents = 0;
  double _confidence = 0;
  int _detectedString = 0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSettings();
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

  Future<void> _loadSettings() async {
    setState(() {
      _currentTuning = GuitarTunings.getById(widget.settings.guitarTuning) ?? GuitarTunings.defaultTuning;
      _selectedString = widget.settings.selectedString;
      _autoDetect = widget.settings.autoDetectStrings;
    });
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
    // Run pitch detection
    final result = _detector.detect(buffer);

    if (result.isValid) {
      final smoothed = _smoother.add(result);
      if (smoothed != null) {
        _detectedFrequency = result.frequency;
        _smoothedFrequency = smoothed;
        _confidence = result.confidence;

        // Find target note
        Note targetNote;
        int stringNumber;

        if (_autoDetect) {
          // Auto-detect nearest string
          targetNote = _findNearestString(_smoothedFrequency);
          stringNumber = _currentTuning.strings.indexWhere((s) => s.targetNote == targetNote) + 1;
        } else {
          // Use selected string
          stringNumber = _selectedString;
          targetNote = _currentTuning.getString(stringNumber)!.targetNote;
        }

        _cents = calculateCents(_smoothedFrequency, targetNote.frequency);
        _detectedString = stringNumber;

        // Update UI
        if (mounted) {
          setState(() {});
        }
      }
    }
  }

  Note _findNearestString(double frequency) {
    Note nearest = _currentTuning.strings.first.targetNote;
    double minDiff = double.infinity;

    for (final string in _currentTuning.strings) {
      final diff = (frequency - string.targetNote.frequency).abs();
      if (diff < minDiff) {
        minDiff = diff;
        nearest = string.targetNote;
      }
    }
    return nearest;
  }

  Future<void> _playReferenceTone(int stringNumber) async {
    final string = _currentTuning.getString(stringNumber);
    if (string != null) {
      await _audioService.playTone(string.targetNote.frequency);
    }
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
        title: Text(l10n.guitarMode),
        actions: [
          PopupMenuButton<String>(
            onSelected: _onTuningSelected,
            itemBuilder: (context) => GuitarTunings.presets.map((tuning) {
              return PopupMenuItem(
                value: tuning.id,
                child: Row(
                  children: [
                    if (_currentTuning.id == tuning.id)
                      Icon(Icons.check, size: 18, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(tuning.name),
                  ],
                ),
              );
            }).toList(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _currentTuning.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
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
          // String selector
          StringSelector(
            tuning: _currentTuning,
            selectedString: _selectedString,
            autoDetect: _autoDetect,
            onStringSelected: (string) {
              setState(() => _selectedString = string);
              widget.settings.setSelectedString(string);
            },
            onAutoDetectChanged: (value) {
              setState(() {
                _autoDetect = value;
                if (value) _selectedString = 0;
              });
              widget.settings.setAutoDetectStrings(value);
              widget.settings.setSelectedString(value ? 0 : _selectedString);
            },
          ),

          const SizedBox(height: 24),

          // String indicator
          StringIndicator(
            tuning: _currentTuning,
            detectedString: _detectedString,
            selectedString: _selectedString,
          ),

          const SizedBox(height: 32),

          // Tuning needle
          TuningNeedle(
            cents: _cents,
            inTuneRange: PitchConfig.guitar.inTuneCents,
            showCentsValue: widget.settings.showCents,
            width: MediaQuery.of(context).size.width - 32,
          ),

          const SizedBox(height: 16),

          // Status text
          _buildStatusText(context),

          const SizedBox(height: 24),

          // Reference tone buttons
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
        'Play a string...',
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
        ),
      );
    }

    String text;
    Color color;
    IconData icon;

    if (_cents.abs() <= PitchConfig.guitar.inTuneCents) {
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

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 8),
        Text(text, style: theme.textTheme.titleLarge?.copyWith(color: color, fontWeight: FontWeight.w600)),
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
          children: List.generate(6, (index) {
            final stringNum = 6 - index;
            final string = _currentTuning.getString(stringNum)!;
            return OutlinedButton.icon(
              onPressed: () => _playReferenceTone(stringNum),
              icon: const Icon(Icons.volume_up, size: 18),
              label: Text('${string.displayName} (${string.targetNote.frequency.toStringAsFixed(1)} Hz)'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            );
          }),
        ),
      ],
    );
  }

  void _onTuningSelected(String tuningId) {
    final tuning = GuitarTunings.getById(tuningId);
    if (tuning != null) {
      setState(() {
        _currentTuning = tuning;
        _smoother.clear();
      });
      widget.settings.setGuitarTuning(tuningId);
    }
  }
}