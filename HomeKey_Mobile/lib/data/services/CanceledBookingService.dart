import 'package:dio/dio.dart';

import '../../Basic/dio_factory.dart';

class CanceledBookingService {
  final Dio _dio = DioFactory.getDio();

  Future<Response> getCanceledBookings({required String token}) async {
    try {
      final headers = {
        'Authorization': 'Bearer $token',
      };

      final response = await _dio.get(
        'bookings/canceled',
        options: Options(headers: headers),
      );

      return response;
    } on DioException catch (e) {
      rethrow;
    }
  }
}