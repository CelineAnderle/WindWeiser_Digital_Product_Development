import 'package:dio/dio.dart';

import 'models/analytics_models.dart';

abstract interface class AnalyticsRepository {
  Future<AnalyticsHub> fetchHub();
  Future<LiveErzeugung> fetchLive();
  Future<AusbauZeitstrahl> fetchAusbau();
  Future<BuergerenergieAnteil> fetchBuergerenergie();
  Future<InvestData> fetchInvest();
  Future<HerstellerLandschaft> fetchHersteller();
}

class HttpAnalyticsRepository implements AnalyticsRepository {
  HttpAnalyticsRepository(this._dio);

  final Dio _dio;

  @override
  Future<AnalyticsHub> fetchHub() async {
    final response = await _dio.get<Map<String, dynamic>>('/analysen/hub');
    return AnalyticsHub.fromJson(response.data!);
  }

  @override
  Future<LiveErzeugung> fetchLive() async {
    final response = await _dio.get<Map<String, dynamic>>('/analysen/live');
    return LiveErzeugung.fromJson(response.data!);
  }

  @override
  Future<AusbauZeitstrahl> fetchAusbau() async {
    final response = await _dio.get<Map<String, dynamic>>('/analysen/ausbau');
    return AusbauZeitstrahl.fromJson(response.data!);
  }

  @override
  Future<BuergerenergieAnteil> fetchBuergerenergie() async {
    final response =
        await _dio.get<Map<String, dynamic>>('/analysen/buergerenergie');
    return BuergerenergieAnteil.fromJson(response.data!);
  }

  @override
  Future<InvestData> fetchInvest() async {
    final response = await _dio.get<Map<String, dynamic>>('/analysen/investieren');
    return InvestData.fromJson(response.data!);
  }

  @override
  Future<HerstellerLandschaft> fetchHersteller() async {
    final response = await _dio.get<Map<String, dynamic>>('/analysen/hersteller');
    return HerstellerLandschaft.fromJson(response.data!);
  }
}
