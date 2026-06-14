import 'package:dio/dio.dart';
import '../../Basic/dio_factory.dart';

class BookingService {
  final Dio _dio = DioFactory.getDio();

  Future<Response> createBooking({
    required String apartmentName,
    required String startDate,
    required String endDate,
    required String token,
  }) async {
    final FormData formData = FormData.fromMap({
      'appartment_name': apartmentName,
      'start_date': startDate,
      'end_date': endDate,
    });

    return await _dio.post(
      'bookings',
      data: formData,
      options: Options(
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ),
    );
  }
}