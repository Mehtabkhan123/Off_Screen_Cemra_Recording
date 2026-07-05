import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';
import '../bloc/recording_bloc.dart';

class RecordingFab extends StatelessWidget {
  final RecordingState state;
  final VoidCallback onStart;
  final VoidCallback onStop;

  const RecordingFab({
    super.key,
    required this.state,
    required this.onStart,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = state.isActive;
    final isStopping = state.isStopping;

    if (isStopping) {
      return FloatingActionButton.extended(
        onPressed: null,
        backgroundColor: Colors.grey[800],
        label: const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        ),
        icon: const SizedBox.shrink(),
      );
    }

    return FloatingActionButton.extended(
      onPressed: isActive ? onStop : onStart,
      backgroundColor:
          isActive ? Colors.grey[800] : AppTheme.recordingRed,
      foregroundColor: Colors.white,
      elevation: 6,
      icon: AnimatedSwitcher(
        duration: 200.ms,
        child: Icon(
          isActive ? Icons.stop_rounded : Icons.fiber_manual_record,
          key: ValueKey(isActive),
          size: 26,
          color: isActive ? AppTheme.recordingRed : Colors.white,
        ),
      ),
      label: AnimatedSwitcher(
        duration: 200.ms,
        child: Text(
          isActive ? 'Stop' : 'Record',
          key: ValueKey(isActive),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

class RecordingControls extends StatelessWidget {
  final RecordingState state;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onStop;

  const RecordingControls({
    super.key,
    required this.state,
    required this.onPause,
    required this.onResume,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    final isPaused = state.isPaused;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Pause / Resume
          _ControlButton(
            icon: isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            label: isPaused ? 'Resume' : 'Pause',
            color: isPaused ? AppTheme.successGreen : AppTheme.pausedAmber,
            onTap: isPaused ? onResume : onPause,
          ),
          const SizedBox(width: 24),
          // Stop
          _ControlButton(
            icon: Icons.stop_rounded,
            label: 'Stop',
            color: AppTheme.recordingRed,
            onTap: onStop,
            isLarge: true,
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.4, duration: 300.ms, curve: Curves.easeOut);
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool isLarge;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = isLarge ? 72.0 : 60.0;
    final iconSize = isLarge ? 30.0 : 24.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(size / 2),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(size / 2),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color.withOpacity(0.4), width: 2),
              ),
              child: Icon(icon, color: color, size: iconSize),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
