import 'dart:io';
import 'package:dio/dio.dart';

import '../../Basic/dio_factory.dart';

class AuthRepository {
  final Dio _dio = DioFactory.getDio();

  Future<String> register({
    required String firstName,
    required String lastName,
    required String phone,
    required String password,
    required String passwordConfirmation,
    required File imageFile,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        'first_name': firstName,
        'last_name': lastName,
        'phone': phone,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'role': 'tenant',
        'birthday': '2005-01-01',
        'files': await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split('/').last,
        ),
      });

      var response = await _dio.post(
        'register',
        data: formData,
        options: Options(headers: {'Accept': 'application/json'}),
      );

      return response.data['message'];
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "An error occurred during the registration process";
    }
  }
}