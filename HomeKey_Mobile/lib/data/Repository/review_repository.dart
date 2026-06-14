import 'package:dio/dio.dart';

import '../services/review_service.dart';

class ReviewRepository {
  final ReviewService _service;

  ReviewRepository(this._service);

  Future<String> addReview({
    required String apartmentName,
    required String token,
    required String rating,
  }) async {
    try {
      await _service.addReview(
        apartmentName: apartmentName,
        token: token,
        rating: rating,
      );
      return "The rating has been added successfully";
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "Error connecting to the server";
    } catch (e) {
      throw "An unexpected error occurred";
    }
  }
}