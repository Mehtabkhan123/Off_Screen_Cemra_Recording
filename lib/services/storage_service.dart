import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/recording_model.dart';

class StorageService {
  static const String _recordingsKey = 'recordings_index';

  late String _recordingsDir;
  final List<RecordingModel> _recordings = [];

  String get recordingsDirectory => _recordingsDir;

  Future<void> init() async {
    final appDir = await getApplicationDocumentsDirectory();
    _recordingsDir = '${appDir.path}/ScreenRecPro';
    await Directory(_recordingsDir).create(recursive: true);
    await _loadRecordings();
  }

  Future<void> _loadRecordings() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_recordingsKey) ?? [];
    _recordings.clear();
    for (final jsonStr in jsonList) {
      try {
        final map = jsonDecode(jsonStr) as Map<String, dynamic>;
        final recording = RecordingModel.fromJson(map);
        // Only include recordings where the file still exists
        if (File(recording.filePath).existsSync()) {
          _recordings.add(recording);
        }
      } catch (_) {}
    }
    // Sort newest first
    _recordings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> _saveRecordings() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _recordings
        .map((r) => jsonEncode(r.toJson()))
        .toList();
    await prefs.setStringList(_recordingsKey, jsonList);
  }

  List<RecordingModel> getRecordings() => List.unmodifiable(_recordings);

  Future<void> addRecording(RecordingModel recording) async {
    _recordings.insert(0, recording);
    await _saveRecordings();
  }

  Future<void> deleteRecording(String id) async {
    final index = _recordings.indexWhere((r) => r.id == id);
    if (index == -1) return;

    final recording = _recordings[index];
    try {
      final file = File(recording.filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}

    _recordings.removeAt(index);
    await _saveRecordings();
  }

  Future<void> deleteAllRecordings() async {
    for (final recording in _recordings) {
      try {
        final file = File(recording.filePath);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }
    _recordings.clear();
    await _saveRecordings();
  }

  /// Generate a unique file path for a new recording
  String generateFilePath() {
    final now = DateTime.now();
    final timestamp = '${now.year}${_pad(now.month)}${_pad(now.day)}_'
        '${_pad(now.hour)}${_pad(now.minute)}${_pad(now.second)}';
    return '$_recordingsDir/recording_$timestamp.mp4';
  }

  String _pad(int n) => n.toString().padLeft(2, '0');

  /// Refresh recordings from disk (re-scan directory)
  Future<List<RecordingModel>> refreshRecordings() async {
    await _loadRecordings();
    return getRecordings();
  }

  Future<int> getTotalStorageUsed() async {
    int total = 0;
    for (final recording in _recordings) {
      try {
        total += await File(recording.filePath).length();
      } catch (_) {}
    }
    return total;
  }
}
