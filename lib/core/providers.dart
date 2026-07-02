import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'location/device_location_service.dart';
import 'network/dio_client.dart';

/// Gemeinsamer Dio-Client für alle Repositories.
final dioProvider = Provider<Dio>((ref) => createDio());

final deviceLocationServiceProvider = Provider<DeviceLocationService>(
  (ref) => const DeviceLocationService(),
);
