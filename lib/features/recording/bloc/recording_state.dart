part of 'recording_bloc.dart';

enum RecordingPhase { idle, countdown, recording, paused, stopping, saved }

class RecordingState extends Equatable {
  final RecordingPhase phase;
  final Duration elapsed;
  final int countdownValue;
  final RecordingModel? lastSaved;
  final String? errorMessage;
  final RecordingSettings settings;

  const RecordingState({
    this.phase = RecordingPhase.idle,
    this.elapsed = Duration.zero,
    this.countdownValue = 3,
    this.lastSaved,
    this.errorMessage,
    this.settings = const RecordingSettings(),
  });

  bool get isIdle => phase == RecordingPhase.idle;
  bool get isCountdown => phase == RecordingPhase.countdown;
  bool get isRecording => phase == RecordingPhase.recording;
  bool get isPaused => phase == RecordingPhase.paused;
  bool get isStopping => phase == RecordingPhase.stopping;
  bool get isActive => isRecording || isPaused;

  RecordingState copyWith({
    RecordingPhase? phase,
    Duration? elapsed,
    int? countdownValue,
    RecordingModel? lastSaved,
    String? errorMessage,
    bool clearError = false,
    bool clearLastSaved = false,
    RecordingSettings? settings,
  }) {
    return RecordingState(
      phase: phase ?? this.phase,
      elapsed: elapsed ?? this.elapsed,
      countdownValue: countdownValue ?? this.countdownValue,
      lastSaved: clearLastSaved ? null : (lastSaved ?? this.lastSaved),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      settings: settings ?? this.settings,
    );
  }

  @override
  List<Object?> get props => [
        phase,
        elapsed,
        countdownValue,
        lastSaved?.id,
        errorMessage,
        settings.quality,
        settings.audioEnabled,
        settings.micEnabled,
        settings.frontCameraOverlay,
        settings.touchIndicator,
      ];
}
