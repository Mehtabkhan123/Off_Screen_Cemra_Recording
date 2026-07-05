part of 'recording_bloc.dart';

abstract class RecordingEvent extends Equatable {
  const RecordingEvent();
  @override
  List<Object?> get props => [];
}

class RecordingStartRequested extends RecordingEvent {
  const RecordingStartRequested();
}

class RecordingStopRequested extends RecordingEvent {
  const RecordingStopRequested();
}

class RecordingPauseRequested extends RecordingEvent {
  const RecordingPauseRequested();
}

class RecordingResumeRequested extends RecordingEvent {
  const RecordingResumeRequested();
}

class RecordingStatusUpdated extends RecordingEvent {
  final RecordingStatus status;
  const RecordingStatusUpdated(this.status);
  @override
  List<Object?> get props => [status];
}

class RecordingElapsedUpdated extends RecordingEvent {
  final Duration elapsed;
  const RecordingElapsedUpdated(this.elapsed);
  @override
  List<Object?> get props => [elapsed];
}

class RecordingErrorOccurred extends RecordingEvent {
  final String message;
  const RecordingErrorOccurred(this.message);
  @override
  List<Object?> get props => [message];
}

class RecordingSettingsUpdated extends RecordingEvent {
  final RecordingSettings settings;
  const RecordingSettingsUpdated(this.settings);
  @override
  List<Object?> get props => [settings];
}

class RecordingErrorDismissed extends RecordingEvent {
  const RecordingErrorDismissed();
}
