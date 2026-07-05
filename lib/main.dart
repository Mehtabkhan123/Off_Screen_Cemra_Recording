import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';


import 'app.dart';
import 'features/recording/bloc/recording_bloc.dart';
import 'features/settings/bloc/settings_bloc.dart';
import 'services/permission_service.dart';
import 'services/recording_service.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Enable edge-to-edge display
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final prefs = await SharedPreferences.getInstance();
  final storageService = StorageService();
  final permissionService = PermissionService();
  final recordingService = RecordingService(storageService: storageService);

  await storageService.init();

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<StorageService>(create: (_) => storageService),
        RepositoryProvider<PermissionService>(create: (_) => permissionService),
        RepositoryProvider<RecordingService>(create: (_) => recordingService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<SettingsBloc>(
            create: (ctx) => SettingsBloc(prefs: prefs)..add(SettingsLoaded()),
          ),
          BlocProvider<RecordingBloc>(
            create: (ctx) => RecordingBloc(
              recordingService: ctx.read<RecordingService>(),
              permissionService: ctx.read<PermissionService>(),
              storageService: ctx.read<StorageService>(),
            ),
          ),
        ],
        child: const ScreenRecorderApp(),
      ),
    ),
  );
}
