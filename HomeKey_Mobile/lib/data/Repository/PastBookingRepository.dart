import 'package:dio/dio.dart';
import '../services/PastBookingService.dart';

class PastBookingRepository {
  final PastBookingService service;

  PastBookingRepository(this.service);

  Future<List<dynamic>> getPastBookings({required String token}) async {
    try {
      final response = await service.getPastBookings(token: token);

      if (response.statusCode == 200) {
        final List<dynamic> bookingsData = response.data is List
            ? response.data
            : (response.data['data'] ?? []);

        return bookingsData;
      } else {
        throw Exception(response.statusMessage ?? "Failed to fetch past bookings");
      }
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        throw Exception(e.response?.data['message'] ?? "Server Error");
      }
      throw Exception("Network error, please try again.");
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}