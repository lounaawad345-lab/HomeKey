import 'package:dio/dio.dart';
import '../../Basic/dio_factory.dart';

class GovernorateRepository {
  final Dio _dio = DioFactory.getDio();

  Future<List<dynamic>> getAllGovernorates(String token) async {
    try {
      final response = await _dio.get(
        'governorates',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['data'] != null) {
        return response.data['data'] as List;
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }
}