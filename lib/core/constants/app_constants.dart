class AppConstants {
  AppConstants._();

  static const String appName = 'ScreenRec Pro';
  static const String recordingFolderName = 'ScreenRecPro';

  // Notification
  static const String notificationChannelId = 'screen_recording_channel';
  static const String notificationChannelName = 'Screen Recording';
  static const String notificationTitle = 'Recording in Progress';
  static const String notificationMessage = 'ScreenRec Pro is recording your screen.';

  // Settings keys
  static const String keyThemeMode = 'theme_mode';
  static const String keyVideoQuality = 'video_quality';
  static const String keyAudioEnabled = 'audio_enabled';
  static const String keyMicEnabled = 'mic_enabled';
  static const String keyShowCountdown = 'show_countdown';
  static const String keyCountdownSeconds = 'countdown_seconds';

  // Quality presets
  static const Map<String, Map<String, dynamic>> qualityPresets = {
    'low': {'label': '480p', 'width': 854, 'height': 480, 'bitrate': 1000000},
    'medium': {'label': '720p', 'width': 1280, 'height': 720, 'bitrate': 2500000},
    'high': {'label': '1080p', 'width': 1920, 'height': 1080, 'bitrate': 5000000},
  };
}
