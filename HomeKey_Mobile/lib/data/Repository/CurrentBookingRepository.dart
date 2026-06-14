import 'package:dio/dio.dart';
import '../services/CurrentBookingService.dart';

class CurrentBookingRepository {
  final CurrentBookingService service;

  CurrentBookingRepository(this.service);

  Future<List<dynamic>> getCurrentBookings({required String token}) async {
    try {
      final response = await service.getCurrentBookings(token: token);

      if (response.statusCode == 200) {
        final List<dynamic> bookingsData = response.data is List
            ? response.data
            : (response.data['data'] ?? []);

        return bookingsData;
      } else {
        throw Exception(response.statusMessage ?? "Failed to fetch current bookings");
      }
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        throw Exception(e.response?.data['message'] ?? "Server Error");
      }
      throw Exception("Network error, please check your internet connection.");
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}