import 'package:dio/dio.dart';
import '../../Basic/dio_factory.dart';

class CurrentBookingService {
  final Dio _dio = DioFactory.getDio();

  Future<Response> getCurrentBookings({required String token}) async {
    try {
      final headers = {
        'Authorization': 'Bearer $token',
      };

      final response = await _dio.get(
        'bookings/current',
        options: Options(headers: headers),
      );

      return response;
    } on DioException catch (e) {
      rethrow;
    }
  }
}