import 'package:dio/dio.dart';

import 'models/windparks_models.dart';

abstract interface class WindparksRepository {
  Future<WindparksHubData> fetchHub();
  Future<List<SavedPark>> fetchSaved();
  Future<List<SearchSuggestion>> search(String query);
  Future<NearbyPark> fetchNearestPark({
    required double latitude,
    required double longitude,
  });
  Future<List<NearbyPark>> fetchParksNearby({
    required double latitude,
    required double longitude,
    required double radiusKm,
  });
  Future<ParkDetail> fetchParkDetail(
    String id, {
    double? latitude,
    double? longitude,
  });
  Future<ParkLive> fetchParkLive(String id);
  Future<ParkImpact> fetchParkImpact(String id);
  Future<ParkSize> fetchParkSize(String id);
  Future<ParkTech> fetchParkTech(String id);
}

class HttpWindparksRepository implements WindparksRepository {
  HttpWindparksRepository(this._dio);

  final Dio _dio;

  @override
  Future<WindparksHubData> fetchHub() async {
    final response = await _dio.get<Map<String, dynamic>>('/windparks/hub');
    return WindparksHubData.fromJson(response.data!);
  }

  @override
  Future<List<SavedPark>> fetchSaved() async {
    final response = await _dio.get<List<dynamic>>('/windparks/saved');
    return response.data!
        .map((e) => SavedPark.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<SearchSuggestion>> search(String query) async {
    final response = await _dio.get<List<dynamic>>(
      '/windparks/search',
      queryParameters: {'q': query},
    );
    return response.data!
        .map((e) => SearchSuggestion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<NearbyPark> fetchNearestPark({
    required double latitude,
    required double longitude,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/windparks/nearby',
      queryParameters: {'lat': latitude, 'lng': longitude},
    );
    return NearbyPark.fromJson(response.data!);
  }

  @override
  Future<List<NearbyPark>> fetchParksNearby({
    required double latitude,
    required double longitude,
    required double radiusKm,
  }) async {
    final response = await _dio.get<List<dynamic>>(
      '/windparks/umkreis',
      queryParameters: {
        'lat': latitude,
        'lng': longitude,
        'radius_km': radiusKm,
      },
    );
    return response.data!
        .map((e) => NearbyPark.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ParkDetail> fetchParkDetail(
    String id, {
    double? latitude,
    double? longitude,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/windparks/detail/$id',
      queryParameters: {
        'lat': ?latitude,
        'lng': ?longitude,
      },
    );
    return ParkDetail.fromJson(response.data!);
  }

  @override
  Future<ParkLive> fetchParkLive(String id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/windparks/$id/live',
    );
    return ParkLive.fromJson(response.data!);
  }

  @override
  Future<ParkImpact> fetchParkImpact(String id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/windparks/$id/impact',
    );
    return ParkImpact.fromJson(response.data!);
  }

  @override
  Future<ParkSize> fetchParkSize(String id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/windparks/$id/size',
    );
    return ParkSize.fromJson(response.data!);
  }

  @override
  Future<ParkTech> fetchParkTech(String id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/windparks/$id/tech',
    );
    return ParkTech.fromJson(response.data!);
  }
}
