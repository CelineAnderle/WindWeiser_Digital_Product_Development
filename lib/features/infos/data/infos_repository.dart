import 'package:dio/dio.dart';

import 'models/info_article.dart';
import 'models/infos_overview.dart';

abstract interface class InfosRepository {
  Future<InfosOverview> fetchOverview();
  Future<InfoArticle> fetchArticle(String id);
}

class HttpInfosRepository implements InfosRepository {
  HttpInfosRepository(this._dio);

  final Dio _dio;

  @override
  Future<InfosOverview> fetchOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/infos/overview');
    return InfosOverview.fromJson(response.data!);
  }

  @override
  Future<InfoArticle> fetchArticle(String id) async {
    final response =
        await _dio.get<Map<String, dynamic>>('/infos/articles/$id');
    return InfoArticle.fromJson(response.data!);
  }
}
