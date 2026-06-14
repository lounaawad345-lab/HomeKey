import 'package:dio/dio.dart';
import '../../Basic/dio_factory.dart';

class AuthService {
  final Dio _dio = DioFactory.getDio();

  Future<String> logout(String token) async {
    try {
      final response = await _dio.delete(
        'logout',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return response.data['message'] ?? "Logout Successful";
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "Failed to logout";
    }
  }
}