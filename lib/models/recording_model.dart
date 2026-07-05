import 'dart:io';

class RecordingModel {
  final String id;
  final String filePath;
  final DateTime createdAt;
  final Duration duration;
  final String quality;
  final bool hasAudio;
  final int? fileSizeBytes;

  const RecordingModel({
    required this.id,
    required this.filePath,
    required this.createdAt,
    required this.duration,
    required this.quality,
    required this.hasAudio,
    this.fileSizeBytes,
  });

  String get fileName => filePath.split('/').last;

  bool get fileExists => File(filePath).existsSync();

  Future<int> get fileSize async {
    if (fileSizeBytes != null) return fileSizeBytes!;
    try {
      return await File(filePath).length();
    } catch (_) {
      return 0;
    }
  }

  RecordingModel copyWith({
    String? id,
    String? filePath,
    DateTime? createdAt,
    Duration? duration,
    String? quality,
    bool? hasAudio,
    int? fileSizeBytes,
  }) {
    return RecordingModel(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      createdAt: createdAt ?? this.createdAt,
      duration: duration ?? this.duration,
      quality: quality ?? this.quality,
      hasAudio: hasAudio ?? this.hasAudio,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'filePath': filePath,
        'createdAt': createdAt.toIso8601String(),
        'duration': duration.inMilliseconds,
        'quality': quality,
        'hasAudio': hasAudio,
        'fileSizeBytes': fileSizeBytes,
      };

  factory RecordingModel.fromJson(Map<String, dynamic> json) => RecordingModel(
        id: json['id'] as String,
        filePath: json['filePath'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        duration: Duration(milliseconds: json['duration'] as int),
        quality: json['quality'] as String? ?? 'medium',
        hasAudio: json['hasAudio'] as bool? ?? false,
        fileSizeBytes: json['fileSizeBytes'] as int?,
      );
}
