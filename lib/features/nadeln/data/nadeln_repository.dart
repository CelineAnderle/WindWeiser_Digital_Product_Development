import 'package:dio/dio.dart';

import 'models/nadeln_models.dart';

abstract interface class NadelnRepository {
  Future<NadelnOverview> fetchOverview();
  Future<BundeslaenderList> fetchBundeslaender();
  Future<BundeslandDetail> fetchBundesland(String id);
  Future<EigenschaftenList> fetchEigenschaften();
  Future<MomenteList> fetchMomente();
}

class HttpNadelnRepository implements NadelnRepository {
  HttpNadelnRepository(this._dio);

  final Dio _dio;

  @override
  Future<NadelnOverview> fetchOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/nadeln/overview');
    return NadelnOverview.fromJson(response.data!);
  }

  @override
  Future<BundeslaenderList> fetchBundeslaender() async {
    final response =
        await _dio.get<Map<String, dynamic>>('/nadeln/bundeslaender');
    return BundeslaenderList.fromJson(response.data!);
  }

  @override
  Future<BundeslandDetail> fetchBundesland(String id) async {
    final response =
        await _dio.get<Map<String, dynamic>>('/nadeln/bundesland/$id');
    return BundeslandDetail.fromJson(response.data!);
  }

  @override
  Future<EigenschaftenList> fetchEigenschaften() async {
    final response =
        await _dio.get<Map<String, dynamic>>('/nadeln/eigenschaften');
    return EigenschaftenList.fromJson(response.data!);
  }

  @override
  Future<MomenteList> fetchMomente() async {
    final response = await _dio.get<Map<String, dynamic>>('/nadeln/momente');
    return MomenteList.fromJson(response.data!);
  }
}
