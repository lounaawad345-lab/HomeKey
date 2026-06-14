import 'package:dio/dio.dart';
import '../services/BookingCancelService.dart';

class BookingCancelRepository {
  final BookingCancelService service;

  BookingCancelRepository(this.service);

  Future<String> cancelBooking({
    required String token,
    required int bookingId,
  }) async {
    try {
      final response = await service.cancelBooking(
        token: token,
        bookingId: bookingId,
      );

      if (response.statusCode == 200) {
        return response.data['message'] ?? "Booking has been canceled successfully.";
      } else {
        throw Exception(response.statusMessage ?? "Failed to cancel booking");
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