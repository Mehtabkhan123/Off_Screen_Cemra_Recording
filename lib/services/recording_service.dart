import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_screen_recording/flutter_screen_recording.dart';
import 'package:uuid/uuid.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../models/recording_model.dart';
import '../models/recording_settings.dart';
import 'storage_service.dart';

enum RecordingStatus { idle, countdown, recording, paused, stopping }

class RecordingService {
  final StorageService storageService;
  final _uuid = const Uuid();

  RecordingStatus _status = RecordingStatus.idle;
  DateTime? _startTime;
  Duration _elapsed = Duration.zero;
  Timer? _timer;
  String? _currentFilePath;
  RecordingSettings _settings = const RecordingSettings();

  final _statusController = StreamController<RecordingStatus>.broadcast();
  final _elapsedController = StreamController<Duration>.broadcast();
  final _errorController = StreamController<String>.broadcast();

  Stream<RecordingStatus> get statusStream => _statusController.stream;
  Stream<Duration> get elapsedStream => _elapsedController.stream;
  Stream<String> get errorStream => _errorController.stream;

  RecordingStatus get status => _status;
  Duration get elapsed => _elapsed;
  RecordingSettings get settings => _settings;

  RecordingService({required this.storageService});

  void updateSettings(RecordingSettings settings) {
    _settings = settings;
  }

  Future<bool> startRecording() async {
    if (_status != RecordingStatus.idle) return false;

    try {
      _currentFilePath = storageService.generateFilePath();
      final title = 'rec_${DateTime.now().millisecondsSinceEpoch}';

      bool started;
      if (_settings.audioEnabled && _settings.micEnabled) {
        started = await FlutterScreenRecording.startRecordScreenAndAudio(title);
      } else {
        started = await FlutterScreenRecording.startRecordScreen(
          title,
          titleNotification: 'Screen Recording',
          messageNotification: 'ScreenRec Pro is recording your screen.',
        );
      }

      if (!started) {
        _emitError('Failed to start recording. Please try again.');
        return false;
      }

      _status = RecordingStatus.recording;
      _startTime = DateTime.now();
      _elapsed = Duration.zero;
      _startTimer();
      _statusController.add(_status);

      // Keep screen on during recording
      await WakelockPlus.enable();

      return true;
    } catch (e) {
      _emitError('Recording error: ${e.toString()}');
      return false;
    }
  }

  Future<RecordingModel?> stopRecording() async {
    if (_status != RecordingStatus.recording &&
        _status != RecordingStatus.paused) {
      return null;
    }

    try {
      _status = RecordingStatus.stopping;
      _statusController.add(_status);
      _stopTimer();

      final finalDuration = _elapsed;
      final path = await FlutterScreenRecording.stopRecordScreen;

      await WakelockPlus.disable();

      if (path == null || path.isEmpty) {
        _emitError('Recording could not be saved. File path is empty.');
        _resetState();
        return null;
      }

      // Move or use the path returned by the plugin
      String finalPath = path;

      // If the plugin returns a different path, note it
      if (_currentFilePath != null && _currentFilePath != path) {
        // Try to move the file to our preferred directory
        try {
          final srcFile = File(path);
          if (await srcFile.exists()) {
            await srcFile.copy(_currentFilePath!);
            await srcFile.delete();
            finalPath = _currentFilePath!;
          }
        } catch (_) {
          finalPath = path;
        }
      }

      int? fileSize;
      try {
        fileSize = await File(finalPath).length();
      } catch (_) {}

      final recording = RecordingModel(
        id: _uuid.v4(),
        filePath: finalPath,
        createdAt: _startTime ?? DateTime.now(),
        duration: finalDuration,
        quality: _settings.quality,
        hasAudio: _settings.audioEnabled,
        fileSizeBytes: fileSize,
      );

      await storageService.addRecording(recording);
      _resetState();
      return recording;
    } catch (e) {
      _emitError('Error stopping recording: ${e.toString()}');
      _resetState();
      return null;
    }
  }

  Future<void> pauseRecording() async {
    // Note: flutter_screen_recording doesn't natively support pause.
    // We simulate pause by tracking time offset.
    if (_status != RecordingStatus.recording) return;
    _stopTimer();
    _status = RecordingStatus.paused;
    _statusController.add(_status);
  }

  Future<void> resumeRecording() async {
    if (_status != RecordingStatus.paused) return;
    _status = RecordingStatus.recording;
    _startTime = DateTime.now().subtract(_elapsed);
    _startTimer();
    _statusController.add(_status);
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (_startTime != null) {
        _elapsed = DateTime.now().difference(_startTime!);
        _elapsedController.add(_elapsed);
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _resetState() {
    _status = RecordingStatus.idle;
    _startTime = null;
    _elapsed = Duration.zero;
    _currentFilePath = null;
    _statusController.add(_status);
    _elapsedController.add(_elapsed);
  }

  void _emitError(String message) {
    _errorController.add(message);
  }

  Future<void> dispose() async {
    _stopTimer();
    await _statusController.close();
    await _elapsedController.close();
    await _errorController.close();
  }
}
