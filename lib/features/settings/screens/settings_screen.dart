import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/file_size_formatter.dart';
import '../../../features/recording/bloc/recording_bloc.dart';
import '../../../services/permission_service.dart';
import '../../../services/storage_service.dart';
import '../bloc/settings_bloc.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _storageUsed = '—';

  @override
  void initState() {
    super.initState();
    _loadStorageInfo();
  }

  Future<void> _loadStorageInfo() async {
    final storage = context.read<StorageService>();
    final bytes = await storage.getTotalStorageUsed();
    if (mounted) {
      setState(() => _storageUsed = FileSizeFormatter.format(bytes));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: const BackButton(),
      ),
      body: ListView(
        children: [
          _SectionHeader('Appearance'),
          _buildThemeSection(context),
          _SectionHeader('Recording'),
          _buildRecordingSection(context),
          _SectionHeader('Permissions'),
          _buildPermissionsSection(context),
          _SectionHeader('Storage'),
          _buildStorageSection(context),
          _SectionHeader('About'),
          _buildAboutSection(context),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildThemeSection(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settings) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _ThemeTile(
                  label: 'System Default',
                  icon: Icons.brightness_auto_outlined,
                  isSelected: settings.themeMode == ThemeMode.system,
                  onTap: () => context
                      .read<SettingsBloc>()
                      .add(const ThemeModeChanged(ThemeMode.system)),
                ),
                const Divider(height: 1, indent: 56),
                _ThemeTile(
                  label: 'Light Mode',
                  icon: Icons.light_mode_outlined,
                  isSelected: settings.themeMode == ThemeMode.light,
                  onTap: () => context
                      .read<SettingsBloc>()
                      .add(const ThemeModeChanged(ThemeMode.light)),
                ),
                const Divider(height: 1, indent: 56),
                _ThemeTile(
                  label: 'Dark Mode',
                  icon: Icons.dark_mode_outlined,
                  isSelected: settings.themeMode == ThemeMode.dark,
                  onTap: () => context
                      .read<SettingsBloc>()
                      .add(const ThemeModeChanged(ThemeMode.dark)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecordingSection(BuildContext context) {
    return BlocBuilder<RecordingBloc, RecordingState>(
      builder: (context, state) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.hd_outlined),
                  title: const Text('Video Quality'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.settings.qualityLabel,
                        style: TextStyle(
                          color: AppTheme.recordingRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: () => _showQualityPicker(context, state),
                ),
                const Divider(height: 1, indent: 56),
                SwitchListTile(
                  secondary: Icon(
                    state.settings.audioEnabled
                        ? Icons.mic_outlined
                        : Icons.mic_off_outlined,
                  ),
                  title: const Text('Record Microphone'),
                  subtitle: const Text('Capture audio while recording'),
                  value: state.settings.audioEnabled,
                  onChanged: (val) {
                    context.read<RecordingBloc>().add(
                          RecordingSettingsUpdated(
                            state.settings.copyWith(audioEnabled: val),
                          ),
                        );
                  },
                ),
                const Divider(height: 1, indent: 56),
                SwitchListTile(
                  secondary: const Icon(Icons.timer_outlined),
                  title: const Text('Countdown Timer'),
                  subtitle: const Text('Show countdown before recording starts'),
                  value: state.settings.showCountdown,
                  onChanged: (val) {
                    context.read<RecordingBloc>().add(
                          RecordingSettingsUpdated(
                            state.settings.copyWith(showCountdown: val),
                          ),
                        );
                  },
                ),
                if (state.settings.showCountdown) ...[
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.hourglass_empty_outlined),
                    title: const Text('Countdown Duration'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${state.settings.countdownSeconds}s',
                          style: TextStyle(
                            color: AppTheme.recordingRed,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () => _showCountdownPicker(context, state),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPermissionsSection(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.mic_outlined),
              title: const Text('Microphone'),
              subtitle: const Text('Required for audio recording'),
              trailing: FilledButton.tonal(
                onPressed: () async {
                  final ps = context.read<PermissionService>();
                  await ps.requestRecordingPermissions(withAudio: true);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Permissions requested')),
                    );
                  }
                },
                child: const Text('Request'),
              ),
            ),
            const Divider(height: 1, indent: 56),
            ListTile(
              leading: const Icon(Icons.storage_outlined),
              title: const Text('Storage'),
              subtitle: const Text('Required to save recordings'),
              trailing: FilledButton.tonal(
                onPressed: () async {
                  final ps = context.read<PermissionService>();
                  await ps.requestRecordingPermissions();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Permissions requested')),
                    );
                  }
                },
                child: const Text('Request'),
              ),
            ),
            const Divider(height: 1, indent: 56),
            ListTile(
              leading: const Icon(Icons.open_in_new_outlined),
              title: const Text('Open App Settings'),
              subtitle: const Text('Manage all permissions manually'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.read<PermissionService>().openSettings(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStorageSection(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.folder_outlined),
              title: const Text('Total Storage Used'),
              trailing: Text(
                _storageUsed,
                style: TextStyle(
                  color: AppTheme.recordingRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Divider(height: 1, indent: 56),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
              title: const Text(
                'Delete All Recordings',
                style: TextStyle(color: Colors.redAccent),
              ),
              onTap: () => _confirmDeleteAll(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Version'),
              trailing: Text(
                '1.0.0',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const Divider(height: 1, indent: 56),
            ListTile(
              leading: const Icon(Icons.security_outlined),
              title: const Text('Privacy'),
              subtitle: const Text('All recordings stay on your device'),
              trailing: const Icon(Icons.check_circle, color: Colors.green),
            ),
          ],
        ),
      ),
    );
  }

  void _showQualityPicker(BuildContext context, RecordingState state) {
    final options = [
      ('low', '480p — Low Quality', '~1 Mbps'),
      ('medium', '720p — Medium Quality', '~2.5 Mbps'),
      ('high', '1080p — High Quality', '~5 Mbps'),
    ];

    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text('Video Quality',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ...options.map((opt) => ListTile(
                  title: Text(opt.$2),
                  subtitle: Text(opt.$3),
                  trailing: opt.$1 == state.settings.quality
                      ? Icon(Icons.check, color: AppTheme.recordingRed)
                      : null,
                  onTap: () {
                    Navigator.pop(ctx);
                    context.read<RecordingBloc>().add(
                          RecordingSettingsUpdated(
                            state.settings.copyWith(quality: opt.$1),
                          ),
                        );
                  },
                )),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showCountdownPicker(BuildContext context, RecordingState state) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Countdown Duration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [3, 5, 10].map((sec) {
            return RadioListTile<int>(
              title: Text('$sec seconds'),
              value: sec,
              groupValue: state.settings.countdownSeconds,
              activeColor: AppTheme.recordingRed,
              onChanged: (val) {
                if (val != null) {
                  Navigator.pop(ctx);
                  context.read<RecordingBloc>().add(
                        RecordingSettingsUpdated(
                          state.settings.copyWith(countdownSeconds: val),
                        ),
                      );
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _confirmDeleteAll(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete All Recordings?'),
        content:
            const Text('This will permanently delete all saved recordings. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              final storage = context.read<StorageService>();
              await storage.deleteAllRecordings();
              if (context.mounted) {
                await _loadStorageInfo();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All recordings deleted')),
                );
              }
            },
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 6),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: AppTheme.recordingRed,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeTile({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? AppTheme.recordingRed : null,
      ),
      title: Text(label),
      trailing: isSelected
          ? Icon(Icons.check_circle, color: AppTheme.recordingRed)
          : null,
      onTap: onTap,
    );
  }
}
