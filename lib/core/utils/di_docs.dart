// Extension to make StorageService accessible via BuildContext
// This is used via context.read<StorageService>() throughout the app.
// The repository is registered in main.dart via RepositoryProvider.

// This file serves as documentation for the dependency injection setup.

/// HOW TO ACCESS SERVICES:
/// 
/// Storage:
///   context.read<StorageService>()
/// 
/// Permissions:
///   context.read<PermissionService>()
/// 
/// Recording:
///   context.read<RecordingService>()
/// 
/// Blocs:
///   context.read<RecordingBloc>()
///   context.read<SettingsBloc>()
