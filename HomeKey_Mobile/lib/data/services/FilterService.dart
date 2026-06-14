import 'package:dio/dio.dart';
import '../../Basic/dio_factory.dart';

class FilterService {
  final Dio _dio = DioFactory.getDio();

  Future<Response> filterApartmentsByPrice({
    required String price,
    required String token,
  }) async {
    final FormData formData = FormData.fromMap({
      'price': price,
    });

    return await _dio.post(
      'appartments/filter/price',
      data: formData,
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }

  Future<Response> filterApartmentsByGovernorate({
    required String governorateId,
    required String token,
  }) async {
    final FormData formData = FormData.fromMap({
      'governorate_id': governorateId,
    });

    return await _dio.post(
      'appartments/filter/governorate',
      data: formData,
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }

  Future<Response> filterApartmentsByRooms({
    required String rooms,
    required String token,
  }) async {
    final FormData formData = FormData.fromMap({
      'rooms': rooms,
    });

    return await _dio.post(
      'appartments/filter/rooms',
      data: formData,
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }

  Future<Response> filterApartmentsByCity({
    required String cityId,
    required String token,
  }) async {
    final FormData formData = FormData.fromMap({
      'city_id': cityId,
    });

    return await _dio.post(
      'appartments/filter/city',
      data: formData,
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }
}