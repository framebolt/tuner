library settings_screen;

import 'package:flutter/material.dart';
import 'package:tuner_app/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import '../main.dart';
import '../utils/settings.dart';

class SettingsScreen extends StatefulWidget {
  final AppSettings settings;

  const SettingsScreen({super.key, required this.settings});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late double _a4Frequency;
  late String _themeMode;
  late String _locale;
  late bool _keepScreenOn;
  late bool _showCents;

  @override
  void initState() {
    super.initState();
    _a4Frequency = widget.settings.a4Frequency;
    _themeMode = widget.settings.themeMode;
    _locale = widget.settings.locale;
    _keepScreenOn = widget.settings.keepScreenOn;
    _showCents = widget.settings.showCents;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // A4 Calibration
          _buildSectionHeader(context, l10n.a4Calibration),
          _buildSliderSetting(
            context,
            title: '${l10n.a4Calibration} (${l10n.hertz})',
            value: _a4Frequency,
            min: 430,
            max: 450,
            divisions: 20,
            onChanged: (value) {
              setState(() => _a4Frequency = value);
              widget.settings.setA4Frequency(value);
            },
          ),

          const SizedBox(height: 24),

          // Theme
          _buildSectionHeader(context, l10n.theme),
          _buildRadioSetting<String>(
            context,
            value: _themeMode,
            options: {
              'system': l10n.system,
              'light': l10n.light,
              'dark': l10n.dark,
            },
            onChanged: (value) {
              setState(() => _themeMode = value!);
              widget.settings.setThemeMode(value!);
              TunerApp.of(context)?.setThemeMode(value!);
            },
          ),

          const SizedBox(height: 24),

          // Language
          _buildSectionHeader(context, l10n.language),
          _buildRadioSetting<String>(
            context,
            value: _locale,
            options: {
              'en': l10n.english,
              'ne': l10n.nepali,
            },
            onChanged: (value) {
              setState(() => _locale = value!);
              widget.settings.setLocale(value!);
              TunerApp.of(context)?.setLocale(value!);
            },
          ),

          const SizedBox(height: 24),

          // Display options
          _buildSectionHeader(context, 'Display'),
          SwitchListTile(
            title: Text(l10n.keepScreenOn),
            subtitle: Text('Prevent screen from turning off while tuning'),
            value: _keepScreenOn,
            onChanged: (value) {
              setState(() => _keepScreenOn = value);
              widget.settings.setKeepScreenOn(value);
            },
          ),
          SwitchListTile(
            title: Text(l10n.showCents),
            subtitle: Text('Show cents value on tuning needle'),
            value: _showCents,
            onChanged: (value) {
              setState(() => _showCents = value);
              widget.settings.setShowCents(value);
            },
          ),

          const SizedBox(height: 24),

          // About
          _buildSectionHeader(context, l10n.about),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.about),
            subtitle: Text('Guitar & Flute Tuner'),
            trailing: Text('v1.0.0'),
            onTap: _showAboutDialog,
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l10n.privacyPolicy),
            subtitle: Text(l10n.audioProcessedLocally),
            onTap: _showPrivacyPolicy,
          ),

          const SizedBox(height: 24),

          // Reset settings
          _buildSectionHeader(context, ''),
          OutlinedButton.icon(
            onPressed: _resetSettings,
            icon: const Icon(Icons.restore),
            label: Text(l10n.resetSettings),
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
              side: BorderSide(color: theme.colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSliderSetting(
    BuildContext context, {
    required String title,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          label: value.toStringAsFixed(0),
          onChanged: onChanged,
        ),
        Text('${value.toStringAsFixed(0)} Hz', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildRadioSetting<T>(
    BuildContext context, {
    required T value,
    required Map<T, String> options,
    required ValueChanged<T?> onChanged,
  }) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: options.entries.map((entry) {
        return ChoiceChip(
          label: Text(entry.value),
          selected: value == entry.key,
          onSelected: (_) => onChanged(entry.key),
        );
      }).toList(),
    );
  }

  void _showAboutDialog() {
    final l10n = AppLocalizations.of(context)!;
    showAboutDialog(
      context: context,
      applicationName: l10n.appTitle,
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.music_note, size: 48),
      children: [
        const Text('A free, offline, ad-free tuner for guitar and flute.'),
        const SizedBox(height: 16),
        Text(l10n.audioProcessedLocally),
      ],
    );
  }

  void _showPrivacyPolicy() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.privacyPolicy),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.audioProcessedLocally),
              const SizedBox(height: 16),
              const Text('This app:'),
              const Text('• Does not collect any personal data'),
              const Text('• Does not upload audio recordings'),
              const Text('• Does not use analytics or tracking'),
              const Text('• Works completely offline'),
              const SizedBox(height: 16),
              const Text('Microphone access is used only for real-time pitch detection.'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.settings)),
        ],
      ),
    );
  }

  void _resetSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.resetSettings),
        content: const Text('Reset all settings to defaults?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              await widget.settings.reset();
              setState(() {
                _a4Frequency = 440.0;
                _themeMode = 'system';
                _locale = 'en';
                _keepScreenOn = false;
                _showCents = true;
              });
              Navigator.pop(context);
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}