import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

const _backendUrlOverride = String.fromEnvironment('BACKEND_URL');

/// Basis-URL des Backends.
///
/// Standard:
/// - Web/Desktop: localhost
/// - Android-Emulator: 10.0.2.2
///
/// Optional kann die URL per `--dart-define=BACKEND_URL=...` überschrieben
/// werden, z. B. auf einem echten Android-Handy per USB mit `adb reverse`:
/// `--dart-define=BACKEND_URL=http://localhost:8000`
String get backendBaseUrl {
  if (_backendUrlOverride.isNotEmpty) return _backendUrlOverride;

  const port = 8000;
  if (kIsWeb) return 'http://localhost:$port';
  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:$port';
  }
  return 'http://localhost:$port';
}

Dio createDio() => Dio(
      BaseOptions(
        baseUrl: backendBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
