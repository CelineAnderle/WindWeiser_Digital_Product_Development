import 'package:dio/dio.dart';

import 'models/home_summary.dart';

/// Schnittstelle für die Home-Daten. Die UI kennt nur diese Abstraktion –
/// dahinter steckt aktuell das Mock-Backend, später das echte Backend.
abstract interface class HomeRepository {
  Future<HomeSummary> fetchSummary();
}

/// Holt die Home-Daten per HTTP vom Backend (`GET /home/summary`).
class HttpHomeRepository implements HomeRepository {
  HttpHomeRepository(this._dio);

  final Dio _dio;

  @override
  Future<HomeSummary> fetchSummary() async {
    final response = await _dio.get<Map<String, dynamic>>('/home/summary');
    return HomeSummary.fromJson(response.data!);
  }
}
