import 'package:dio/dio.dart';
import '../services/CanceledBookingService.dart';

class CanceledBookingRepository {
  final CanceledBookingService service;

  CanceledBookingRepository(this.service);

  Future<List<dynamic>> getCanceledBookings({required String token}) async {
    try {
      final response = await service.getCanceledBookings(token: token);

      if (response.statusCode == 200) {
        print("API Response: ${response.data}");

        final List<dynamic> bookingsData = response.data is List
            ? response.data
            : (response.data['data'] ?? []);

        return bookingsData;
      } else {
        throw Exception("Error: ${response.statusCode}");
      }
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }
}