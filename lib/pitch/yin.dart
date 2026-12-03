library yin;

import 'dart:math';
import 'dart:typed_data';

/// Result of pitch detection
class PitchResult {
  final double frequency; // Detected frequency in Hz
  final double confidence; // 0.0 to 1.0
  final bool isValid;

  const PitchResult({
    required this.frequency,
    required this.confidence,
    required this.isValid,
  });

  factory PitchResult.invalid() => const PitchResult(frequency: 0, confidence: 0, isValid: false);

  @override
  String toString() => 'PitchResult(freq: ${frequency.toStringAsFixed(2)}, conf: ${confidence.toStringAsFixed(3)})';
}

/// YIN pitch detection algorithm implementation
/// Based on "YIN, a fundamental frequency estimator for speech and music" by de Cheveigné and Kawahara
class YinDetector {
  final int sampleRate;
  final int bufferSize;
  final double threshold;
  final double minFrequency;
  final double maxFrequency;

  YinDetector({
    required this.sampleRate,
    required this.bufferSize,
    this.threshold = 0.1,
    this.minFrequency = 60.0,
    this.maxFrequency = 1000.0,
  });

  /// Minimum and maximum period in samples
  int get _minPeriod => (sampleRate / maxFrequency).floor();
  int get _maxPeriod => (sampleRate / minFrequency).floor();

  /// Detect pitch from audio buffer
  PitchResult detect(Float32List buffer) {
    if (buffer.length < bufferSize) {
      return PitchResult.invalid();
    }

    // Step 1: Difference function
    final difference = _differenceFunction(buffer);

    // Step 2: Cumulative mean normalized difference function
    final cmnd = _cumulativeMeanNormalizedDifference(difference);

    // Step 3: Absolute threshold
    final tau = _absoluteThreshold(cmnd);

    if (tau == -1) {
      return PitchResult.invalid();
    }

    // Step 4: Parabolic interpolation for better precision
    final refinedTau = _parabolicInterpolation(cmnd, tau);

    // Step 5: Best local estimate
    final frequency = sampleRate / refinedTau;

    // Confidence based on CMND value at tau
    final confidence = 1.0 - cmnd[tau];

    // Validate frequency range
    if (frequency < minFrequency || frequency > maxFrequency) {
      return PitchResult.invalid();
    }

    return PitchResult(
      frequency: frequency,
      confidence: confidence.clamp(0.0, 1.0),
      isValid: true,
    );
  }

  /// Step 1: Difference function d(τ) = Σ(x[j] - x[j+τ])²
  List<double> _differenceFunction(Float32List buffer) {
    final halfSize = bufferSize ~/ 2;
    final difference = List<double>.filled(halfSize, 0.0);

    for (int tau = 0; tau < halfSize; tau++) {
      double sum = 0.0;
      for (int j = 0; j < halfSize; j++) {
        final delta = buffer[j] - buffer[j + tau];
        sum += delta * delta;
      }
      difference[tau] = sum;
    }
    return difference;
  }

  /// Step 2: Cumulative mean normalized difference function
  List<double> _cumulativeMeanNormalizedDifference(List<double> difference) {
    final halfSize = difference.length;
    final cmnd = List<double>.filled(halfSize, 0.0);
    cmnd[0] = 1.0;

    double runningSum = 0.0;
    for (int tau = 1; tau < halfSize; tau++) {
      runningSum += difference[tau];
      if (runningSum == 0) {
        cmnd[tau] = 1.0;
      } else {
        cmnd[tau] = difference[tau] * tau / runningSum;
      }
    }
    return cmnd;
  }

  /// Step 3: Absolute threshold - find first minimum below threshold
  int _absoluteThreshold(List<double> cmnd) {
    final halfSize = cmnd.length;
    int tau = _minPeriod;

    // Search for first value below threshold
    while (tau < _maxPeriod && tau < halfSize) {
      if (cmnd[tau] < threshold) {
        // Find the minimum in the vicinity
        while (tau + 1 < halfSize && cmnd[tau + 1] < cmnd[tau]) {
          tau++;
        }
        return tau;
      }
      tau++;
    }

    // If no value below threshold, find global minimum in range
    double minVal = double.infinity;
    int minTau = -1;
    for (int t = _minPeriod; t < _maxPeriod && t < halfSize; t++) {
      if (cmnd[t] < minVal) {
        minVal = cmnd[t];
        minTau = t;
      }
    }

    // Only return if minimum is reasonably low
    if (minTau != -1 && minVal < 0.3) {
      return minTau;
    }

    return -1;
  }

  /// Step 4: Parabolic interpolation for sub-sample precision
  double _parabolicInterpolation(List<double> cmnd, int tau) {
    if (tau <= 0 || tau >= cmnd.length - 1) {
      return tau.toDouble();
    }

    final y1 = cmnd[tau - 1];
    final y2 = cmnd[tau];
    final y3 = cmnd[tau + 1];

    // Parabolic interpolation: a*x^2 + b*x + c
    // Vertex at x = -b/(2a)
    final a = (y1 - 2 * y2 + y3) / 2;
    final b = (y3 - y1) / 2;

    if (a == 0) return tau.toDouble();

    final offset = -b / (2 * a);
    return tau + offset;
  }
}

/// Smooths pitch readings using median filter and confidence weighting
class PitchSmoother {
  final int windowSize;
  final double minConfidence;
  final List<PitchResult> _history = [];

  PitchSmoother({
    this.windowSize = 5,
    this.minConfidence = 0.3,
  });

  /// Add a new pitch result and get smoothed frequency
  double? add(PitchResult result) {
    if (!result.isValid || result.confidence < minConfidence) {
      return null;
    }

    _history.add(result);
    if (_history.length > windowSize) {
      _history.removeAt(0);
    }

    if (_history.isEmpty) return null;

    // Median filter on frequencies
    final frequencies = _history.map((r) => r.frequency).toList()..sort();
    final median = frequencies[frequencies.length ~/ 2];

    // Weighted average by confidence for final output
    double weightedSum = 0;
    double weightSum = 0;
    for (final r in _history) {
      final weight = r.confidence * r.confidence; // Square for emphasis
      weightedSum += r.frequency * weight;
      weightSum += weight;
    }

    return weightSum > 0 ? weightedSum / weightSum : median;
  }

  void clear() => _history.clear();
}

/// Configuration for different instrument modes
class PitchConfig {
  final double minFrequency;
  final double maxFrequency;
  final double threshold;
  final int bufferSize;
  final int smoothingWindow;
  final double minConfidence;
  final double inTuneCents;

  const PitchConfig({
    required this.minFrequency,
    required this.maxFrequency,
    required this.threshold,
    required this.bufferSize,
    required this.smoothingWindow,
    required this.minConfidence,
    required this.inTuneCents,
  });

  static const guitar = PitchConfig(
    minFrequency: 60.0,
    maxFrequency: 500.0,
    threshold: 0.15,
    bufferSize: 4096,
    smoothingWindow: 5,
    minConfidence: 0.3,
    inTuneCents: 3.0,
  );

  static const flute = PitchConfig(
    minFrequency: 350.0,
    maxFrequency: 1000.0,
    threshold: 0.12,
    bufferSize: 4096,
    smoothingWindow: 8,
    minConfidence: 0.25,
    inTuneCents: 10.0,
  );
}