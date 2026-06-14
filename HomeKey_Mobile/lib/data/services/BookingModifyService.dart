import 'package:dio/dio.dart';
import '../../Basic/dio_factory.dart';


class BookingModifyService {
  final Dio _dio = DioFactory.getDio();

  Future<Response> modifyBooking({
    required String token,
    required int bookingId,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final headers = {
        'Authorization': 'Bearer $token',
      };

      final data = FormData.fromMap({
        'start_date': startDate,
        'end_date': endDate,
      });

      final response = await _dio.post(
        'bookings/$bookingId/modify',
        options: Options(headers: headers),
        data: data,
      );

      return response;
    } on DioException catch (e) {
      rethrow;
    }
  }
}