import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project1/bloc/review_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/Repository/review_repository.dart';

class ReviewCubit extends Cubit<ReviewState> {
  final ReviewRepository _repo;
  final SharedPreferences _prefs;

  ReviewCubit(this._repo, this._prefs) : super(ReviewInitial());

  void submitReview(String apartmentName, double rating) async {
    emit(ReviewLoading());

    try {
      String? token = _prefs.getString('access_token');

      if (token == null) {
        emit(ReviewError("يجب تسجيل الدخول أولاً"));
        return;
      }
      final int ratingInt = rating.toInt();
      final String message = await _repo.addReview(
        apartmentName: apartmentName,
        token: token,
        rating: ratingInt.toString(),
      );

      emit(ReviewSuccess(message));

    } catch (e) {
      emit(ReviewError(e.toString()));
    }
  }
}