import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/di/injection_container.dart';
import 'core/services/background_service.dart';
import 'core/services/permission_handler_service.dart';
import 'domain/repositories/audio_repository.dart';
import 'domain/repositories/nearby_repository.dart';
import 'presentation/providers/connection_provider.dart';
import 'presentation/providers/music_provider.dart';
import 'presentation/providers/payload_coordinator.dart';
import 'presentation/providers/ptt_provider.dart';
import 'presentation/providers/music_sync_broadcaster.dart';
import 'presentation/providers/voice_ptt_controller.dart';
import 'presentation/providers/permission_provider.dart';
import 'presentation/providers/vox_controller.dart';
import 'presentation/screens/setup_screen.dart';
import 'presentation/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initDependencies();
  await BackgroundService.initialize();
  runApp(const RoomOfflineApp());
}

class RoomOfflineApp extends StatelessWidget {
  const RoomOfflineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ConnectionProvider(sl<NearbyRepository>()),
        ),
        ChangeNotifierProvider(
          create: (_) => PermissionProvider(const PermissionHandlerService()),
        ),
        ChangeNotifierProvider(
          create: (_) => MusicProvider(sl<AudioRepository>()),
        ),
        ChangeNotifierProvider(
          create: (_) => PttProvider(sl<AudioRepository>()),
        ),
        Provider<PayloadCoordinator>(
          create: (context) => PayloadCoordinator(
            nearbyRepository: sl<NearbyRepository>(),
            musicProvider: context.read<MusicProvider>(),
            pttProvider: context.read<PttProvider>(),
            connectionProvider: context.read<ConnectionProvider>(),
          ),
          dispose: (_, coordinator) => coordinator.dispose(),
        ),
        Provider<MusicSyncBroadcaster>(
          create: (context) => MusicSyncBroadcaster(
            nearbyRepository: sl<NearbyRepository>(),
            musicProvider: context.read<MusicProvider>(),
            connectionProvider: context.read<ConnectionProvider>(),
          ),
        ),
        Provider<VoicePttController>(
          create: (context) => VoicePttController(
            nearbyRepository: sl<NearbyRepository>(),
            pttProvider: context.read<PttProvider>(),
            connectionProvider: context.read<ConnectionProvider>(),
          ),
        ),
        Provider<VoxController>(
          create: (context) => VoxController(
            pttController: context.read<VoicePttController>(),
          ),
          dispose: (_, controller) => controller.dispose(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Room Offline',
        theme: AppTheme.buildTheme(),
        home: const SetupScreen(),
      ),
    );
  }
}
