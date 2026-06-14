import 'package:dio/dio.dart';
import '../models/BookingModel.dart';
import '../services/BookingFetchService.dart';

class BookingFetchRepository {
  final BookingFetchService _service = BookingFetchService();

  Future<List<BookingModel>> getAllBookings({required String token}) async {
    try {
      final response = await _service.fetchAllBookings(token: token);

      if (response.statusCode == 200) {
        final List<dynamic> dataList = response.data as List;
        return dataList.map((json) => BookingModel.fromJson(json)).toList();
      }
      throw Exception("Failed to fetch the booking list");
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  String _handleError(dynamic error) {
    if (error is DioException) {
      if (error.response != null) {
        return error.response?.data['message'] ?? "Server error";
      }
      return "Make sure you're connected to the network";
    }
    return "حدث خطأ غير متوقع أثناء جلب الحجوزاتAn unexpected error occurred while fetching the bookings";
  }
}