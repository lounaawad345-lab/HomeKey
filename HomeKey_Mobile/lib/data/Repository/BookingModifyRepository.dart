import 'package:dio/dio.dart';
import '../services/BookingModifyService.dart';

class BookingModifyRepository {
  final BookingModifyService service;

  BookingModifyRepository(this.service);

  Future<String> modifyBooking({
    required String token,
    required int bookingId,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final response = await service.modifyBooking(
        token: token,
        bookingId: bookingId,
        startDate: startDate,
        endDate: endDate,
      );

      if (response.statusCode == 200) {
        return response.data['message'] ?? "Booking modified successfully!";
      } else {
        throw Exception(response.statusMessage ?? "Failed to modify booking");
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