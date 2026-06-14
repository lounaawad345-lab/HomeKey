import 'package:dio/dio.dart';

class FavoriteService {
  final Dio _dio;
  FavoriteService(this._dio);

  Future<Response> addToFavorites({
    required String apartmentName,
    required String token,
  }) async {
    return await _dio.post(
      'favorites',
      data: FormData.fromMap({'appartment_name': apartmentName}),
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }
  Future<List<dynamic>> getFavorites(String token) async {
    final response = await _dio.get(
      'favorites',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    return response.data['data'];
  }
  Future<void> removeFromFavorites({required String apartmentName, required String token}) async {
    final String encodedName = Uri.encodeComponent(apartmentName);

    final response = await _dio.delete(
      'favorites/$encodedName',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }
}