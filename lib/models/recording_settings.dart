class RecordingSettings {
  final String quality;
  final bool audioEnabled;
  final bool micEnabled;
  final bool showCountdown;
  final int countdownSeconds;
  final bool frontCameraOverlay;
  final bool touchIndicator;

  const RecordingSettings({
    this.quality = 'medium',
    this.audioEnabled = true,
    this.micEnabled = true,
    this.showCountdown = true,
    this.countdownSeconds = 3,
    this.frontCameraOverlay = false,
    this.touchIndicator = false,
  });

  RecordingSettings copyWith({
    String? quality,
    bool? audioEnabled,
    bool? micEnabled,
    bool? showCountdown,
    int? countdownSeconds,
    bool? frontCameraOverlay,
    bool? touchIndicator,
  }) {
    return RecordingSettings(
      quality: quality ?? this.quality,
      audioEnabled: audioEnabled ?? this.audioEnabled,
      micEnabled: micEnabled ?? this.micEnabled,
      showCountdown: showCountdown ?? this.showCountdown,
      countdownSeconds: countdownSeconds ?? this.countdownSeconds,
      frontCameraOverlay: frontCameraOverlay ?? this.frontCameraOverlay,
      touchIndicator: touchIndicator ?? this.touchIndicator,
    );
  }

  String get qualityLabel {
    switch (quality) {
      case 'low':
        return '480p';
      case 'high':
        return '1080p';
      default:
        return '720p';
    }
  }
}
