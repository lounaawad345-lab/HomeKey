import 'package:dio/dio.dart';
import '../../Basic/dio_factory.dart';

class ApartmentService {
  final Dio _dio = DioFactory.getDio();


  Future<Response> updateApartment(int id, FormData data, String token) async {
    data.fields.add(MapEntry('_method', 'PUT'));
    return await _dio.post(
      'appartments/$id',
      data: data,
      options: Options(headers: {'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      }),
    );
  }
  Future<Response> deleteApartment(int id, String token) async {
    return await _dio.delete(
      'appartments/$id',
      options: Options(headers: {'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      }),
    );
  }
  Future<Response> getMyApartments(String token) async {
    return await _dio.get(
      'appartments',
      options: Options(headers: {'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      }),
    );
  }
  Future<Response> addApartment({
    required List<String> filePaths,
    required Map<String, dynamic> apartmentData,
    required String token,
  }) async {
    List<MultipartFile> files = [];
    for (var path in filePaths) {
      files.add(await MultipartFile.fromFile(path, filename: path.split('/').last));
    }

    FormData formData = FormData.fromMap({
      ...apartmentData,
      'pictures[]': files,
    });

    return await _dio.post(
      'appartments',
      data: formData,
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      ),
    );
  }
}