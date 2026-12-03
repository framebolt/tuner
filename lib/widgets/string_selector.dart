library string_selector;

import 'package:flutter/material.dart';
import 'package:tuner_app/l10n/app_localizations.dart';
import '../../data/guitar_tunings.dart';

/// Widget for selecting guitar string (auto or manual 1-6)
class StringSelector extends StatelessWidget {
  final GuitarTuning tuning;
  final int selectedString; // 0 = auto, 1-6 = specific string
  final bool autoDetect;
  final ValueChanged<int> onStringSelected;
  final ValueChanged<bool> onAutoDetectChanged;

  const StringSelector({
    super.key,
    required this.tuning,
    required this.selectedString,
    required this.autoDetect,
    required this.onStringSelected,
    required this.onAutoDetectChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      children: [
        // Auto-detect toggle
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(l10n.autoDetect, style: theme.textTheme.bodyMedium),
            const SizedBox(width: 12),
            Switch(
              value: autoDetect,
              onChanged: onAutoDetectChanged,
              activeColor: theme.colorScheme.primary,
            ),
          ],
        ),
        const SizedBox(height: 12),

        // String buttons (6 to 1, thickest to thinnest)
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: List.generate(6, (index) {
            final stringNum = 6 - index; // 6, 5, 4, 3, 2, 1
            final string = tuning.getString(stringNum)!;
            final isSelected = !autoDetect && selectedString == stringNum;

            return _StringButton(
              string: string,
              isSelected: isSelected,
              onTap: autoDetect ? null : () => onStringSelected(stringNum),
            );
          }),
        ),
      ],
    );
  }
}

class _StringButton extends StatelessWidget {
  final GuitarString string;
  final bool isSelected;
  final VoidCallback? onTap;

  const _StringButton({
    required this.string,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDisabled = onTap == null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary
              : isDisabled
                  ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)
                  : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.outline.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    spreadRadius: 1,
                  )
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'String ${string.number}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: isSelected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              string.displayName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurface,
              ),
            ),
            Text(
              '${string.targetNote.frequency.toStringAsFixed(1)} Hz',
              style: theme.textTheme.labelSmall?.copyWith(
                color: isSelected
                    ? theme.colorScheme.onPrimary.withValues(alpha: 0.8)
                    : theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact string indicator for tuning screen
class StringIndicator extends StatelessWidget {
  final GuitarTuning tuning;
  final int detectedString; // 0 = none, 1-6 = detected
  final int selectedString; // 0 = auto, 1-6 = manual

  const StringIndicator({
    super.key,
    required this.tuning,
    required this.detectedString,
    required this.selectedString,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showString = detectedString > 0 ? detectedString : (selectedString > 0 ? selectedString : null);

    if (showString == null) {
      return const SizedBox.shrink();
    }

    final string = tuning.getString(showString)!;
    final isAuto = selectedString == 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAuto ? Icons.radar : Icons.touch_app,
            size: 16,
            color: theme.colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 8),
          Text(
            '${string.displayName} (String ${string.number})',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${string.targetNote.frequency.toStringAsFixed(1)} Hz',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}