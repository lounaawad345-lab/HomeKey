import 'package:dio/dio.dart';

class ReviewService {
  final Dio _dio;

  ReviewService(this._dio);

  Future<Response> addReview({
    required String apartmentName,
    required String token,
    required String rating,
  }) async {
    return await _dio.post(
      'appartments/$apartmentName/reviews',
      data: FormData.fromMap({'rating': rating}),
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }
}