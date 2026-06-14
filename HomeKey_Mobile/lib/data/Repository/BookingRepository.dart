import 'package:dio/dio.dart';
import '../services/BookingService.dart';

class BookingRepository {
  final BookingService _bookingService = BookingService();

  Future<String> bookApartment({
    required String apartmentName,
    required String startDate,
    required String endDate,
    required String token,
  }) async {
    try {
      final response = await _bookingService.createBooking(
        apartmentName: apartmentName,
        startDate: startDate,
        endDate: endDate,
        token: token,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data['message'] ?? "Booking successful!";
      }
      throw Exception("Failed to complete the booking");
    } catch (e) {
      throw Exception(_handleBookingError(e));
    }
  }
  String _handleBookingError(dynamic error) {
    if (error is DioException) {
      if (error.response != null) {
        return error.response?.data['message'] ?? "Server error while booking";
      }
      return "Make sure you're connected to the Internet";
    }
    return "An unexpected error occurred, please try again later";
  }
}