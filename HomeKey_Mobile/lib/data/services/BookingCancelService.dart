import 'package:dio/dio.dart';
import '../../Basic/dio_factory.dart';

class BookingCancelService {
  final Dio _dio = DioFactory.getDio();

  Future<Response> cancelBooking({
    required String token,
    required int bookingId,
  }) async {
    try {
      final headers = {
        'Authorization': 'Bearer $token',
      };

      final response = await _dio.post(
        'bookings/$bookingId/cancel',
        options: Options(headers: headers),
      );

      return response;
    } on DioException catch (e) {
      rethrow;
    }
  }
}