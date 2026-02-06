import 'package:get_it/get_it.dart';

import '../../data/datasources/audio_service.dart';
import '../../data/datasources/nearby_service.dart';
import '../../data/repositories/audio_repository_impl.dart';
import '../../data/repositories/nearby_repository_impl.dart';
import '../../domain/repositories/audio_repository.dart';
import '../../domain/repositories/nearby_repository.dart';

final GetIt sl = GetIt.instance;

void initDependencies({String serviceId = 'room_offline_app'}) {
  sl.registerLazySingleton(() => NearbyService(serviceId: serviceId));
  sl.registerLazySingleton(() => AudioService());

  sl.registerLazySingleton<NearbyRepository>(
    () => NearbyRepositoryImpl(sl<NearbyService>()),
  );
  sl.registerLazySingleton<AudioRepository>(
    () => AudioRepositoryImpl(sl<AudioService>()),
  );
}
