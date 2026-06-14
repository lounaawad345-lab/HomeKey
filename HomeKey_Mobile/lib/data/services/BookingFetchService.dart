import 'package:dio/dio.dart';
import '../../Basic/dio_factory.dart';

class BookingFetchService {
  final Dio _dio = DioFactory.getDio();

  Future<Response> fetchAllBookings({required String token}) async {
    return await _dio.get(
      'bookings/all',
      options: Options(
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ),
    );
  }
}