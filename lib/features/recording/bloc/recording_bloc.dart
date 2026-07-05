import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/recording_model.dart';
import '../../../models/recording_settings.dart';
import '../../../services/permission_service.dart';
import '../../../services/recording_service.dart';
import '../../../services/storage_service.dart';

part 'recording_event.dart';
part 'recording_state.dart';

class RecordingBloc extends Bloc<RecordingEvent, RecordingState> {
  final RecordingService recordingService;
  final PermissionService permissionService;
  final StorageService storageService;

  StreamSubscription<RecordingStatus>? _statusSub;
  StreamSubscription<Duration>? _elapsedSub;
  StreamSubscription<String>? _errorSub;
  Timer? _countdownTimer;

  RecordingBloc({
    required this.recordingService,
    required this.permissionService,
    required this.storageService,
  }) : super(const RecordingState()) {
    on<RecordingStartRequested>(_onStartRequested);
    on<RecordingStopRequested>(_onStopRequested);
    on<RecordingPauseRequested>(_onPauseRequested);
    on<RecordingResumeRequested>(_onResumeRequested);
    on<RecordingStatusUpdated>(_onStatusUpdated);
    on<RecordingElapsedUpdated>(_onElapsedUpdated);
    on<RecordingErrorOccurred>(_onErrorOccurred);
    on<RecordingSettingsUpdated>(_onSettingsUpdated);
    on<RecordingErrorDismissed>(_onErrorDismissed);

    _listenToService();
  }

  void _listenToService() {
    _statusSub = recordingService.statusStream.listen((status) {
      add(RecordingStatusUpdated(status));
    });
    _elapsedSub = recordingService.elapsedStream.listen((elapsed) {
      add(RecordingElapsedUpdated(elapsed));
    });
    _errorSub = recordingService.errorStream.listen((error) {
      add(RecordingErrorOccurred(error));
    });
  }

  Future<void> _onStartRequested(
    RecordingStartRequested event,
    Emitter<RecordingState> emit,
  ) async {
    // Check permissions first
    final permResult = await permissionService.requestRecordingPermissions(
      withAudio: state.settings.audioEnabled,
    );

    if (permResult == PermissionResult.permanentlyDenied) {
      emit(state.copyWith(
        errorMessage: 'Permissions permanently denied. Please enable them in app settings.',
      ));
      return;
    }

    if (permResult == PermissionResult.denied) {
      emit(state.copyWith(
        errorMessage: 'Permissions required to record screen.',
      ));
      return;
    }

    // Show countdown if enabled
    if (state.settings.showCountdown) {
      emit(state.copyWith(
        phase: RecordingPhase.countdown,
        countdownValue: state.settings.countdownSeconds,
        elapsed: Duration.zero,
      ));
      await _runCountdown(emit);
    }

    if (isClosed) return;

    // Start the actual recording
    recordingService.updateSettings(state.settings);
    final started = await recordingService.startRecording();

    if (!started) {
      emit(state.copyWith(phase: RecordingPhase.idle));
    }
  }

  Future<void> _runCountdown(Emitter<RecordingState> emit) async {
    int count = state.settings.countdownSeconds;
    while (count > 0) {
      emit(state.copyWith(
        phase: RecordingPhase.countdown,
        countdownValue: count,
      ));
      await Future.delayed(const Duration(seconds: 1));
      count--;
    }
  }

  Future<void> _onStopRequested(
    RecordingStopRequested event,
    Emitter<RecordingState> emit,
  ) async {
    emit(state.copyWith(phase: RecordingPhase.stopping));
    final recording = await recordingService.stopRecording();

    if (recording != null) {
      emit(state.copyWith(
        phase: RecordingPhase.saved,
        lastSaved: recording,
        elapsed: Duration.zero,
      ));
      // Reset to idle after brief delay
      await Future.delayed(const Duration(seconds: 2));
      if (!isClosed) {
        emit(state.copyWith(
          phase: RecordingPhase.idle,
          clearLastSaved: true,
        ));
      }
    } else {
      emit(state.copyWith(phase: RecordingPhase.idle));
    }
  }

  Future<void> _onPauseRequested(
    RecordingPauseRequested event,
    Emitter<RecordingState> emit,
  ) async {
    await recordingService.pauseRecording();
    emit(state.copyWith(phase: RecordingPhase.paused));
  }

  Future<void> _onResumeRequested(
    RecordingResumeRequested event,
    Emitter<RecordingState> emit,
  ) async {
    await recordingService.resumeRecording();
    emit(state.copyWith(phase: RecordingPhase.recording));
  }

  void _onStatusUpdated(
    RecordingStatusUpdated event,
    Emitter<RecordingState> emit,
  ) {
    RecordingPhase? phase;
    switch (event.status) {
      case RecordingStatus.idle:
        phase = RecordingPhase.idle;
        break;
      case RecordingStatus.recording:
        phase = RecordingPhase.recording;
        break;
      case RecordingStatus.paused:
        phase = RecordingPhase.paused;
        break;
      case RecordingStatus.stopping:
        phase = RecordingPhase.stopping;
        break;
      default:
        break;
    }
    if (phase != null) {
      emit(state.copyWith(phase: phase));
    }
  }

  void _onElapsedUpdated(
    RecordingElapsedUpdated event,
    Emitter<RecordingState> emit,
  ) {
    emit(state.copyWith(elapsed: event.elapsed));
  }

  void _onErrorOccurred(
    RecordingErrorOccurred event,
    Emitter<RecordingState> emit,
  ) {
    emit(state.copyWith(
      phase: RecordingPhase.idle,
      errorMessage: event.message,
    ));
  }

  void _onSettingsUpdated(
    RecordingSettingsUpdated event,
    Emitter<RecordingState> emit,
  ) {
    emit(state.copyWith(settings: event.settings));
    recordingService.updateSettings(event.settings);
  }

  void _onErrorDismissed(
    RecordingErrorDismissed event,
    Emitter<RecordingState> emit,
  ) {
    emit(state.copyWith(clearError: true));
  }

  @override
  Future<void> close() async {
    _statusSub?.cancel();
    _elapsedSub?.cancel();
    _errorSub?.cancel();
    _countdownTimer?.cancel();
    return super.close();
  }
}
