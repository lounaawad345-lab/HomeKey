import 'package:dio/dio.dart';
import '../../Basic/dio_factory.dart';


class CityRepository {
  final Dio _dio = DioFactory.getDio();
  Future<List<dynamic>> getCitiesByGovernorate(int governorateId,String token, {int? govId}) async {
    try {
      final response = await _dio.get('governorates/$governorateId/cities',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );
      if (response.statusCode == 200 && response.data['data'] != null) {
        return response.data['data'] as List<dynamic>;
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }


  Future<List<dynamic>> getAllCitiesCompletely(String token) async {
    try {
      final govResponse = await _dio.get('governorates',
          options: Options(headers: {'Authorization': 'Bearer $token'}));

      List<dynamic> governorates = govResponse.data['data'];
      List<dynamic> allCities = [];

      for (var gov in governorates) {
        final cityResponse = await _dio.get('governorates/${gov['id']}/cities',
            options: Options(headers: {'Authorization': 'Bearer $token'}));

        if (cityResponse.statusCode == 200) {
          allCities.addAll(cityResponse.data['data']);
        }
      }
      return allCities;
    } catch (e) {
      rethrow;
    }
  }
}























/*import 'package:dio/dio.dart';
import 'package:http/http.dart' as dio;
import '../Basic/dio_factory.dart';


class CityRepository {
  final Dio _dio = DioFactory.getDio();

  Future<List<dynamic>> getCitiesByGovernorate(int governorateId,String token, {int? govId}) async {
    try {
      final response = await _dio.get('governorates/$governorateId/cities',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );
      // التأكد من نجاح الطلب ووجود البيانات
      if (response.statusCode == 200 && response.data['data'] != null) {
        return response.data['data'] as List<dynamic>;
      }
      return [];
    } catch (e) {
      // تمرير الخطأ ليتم معالجته في الكيوبت
      rethrow;
    }
  }}*/