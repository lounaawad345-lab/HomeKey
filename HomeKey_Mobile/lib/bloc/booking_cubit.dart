import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/Repository/BookingRepository.dart';
import 'booking_state.dart';

class BookingCubit extends Cubit<BookingState> {
  final BookingRepository repository;

  BookingCubit(this.repository) : super(BookingInitial());

  Future<void> submitBooking({
    required String apartmentName,
    required String startDate,
    required String endDate,
  }) async {
    emit(BookingLoading());
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token') ?? prefs.getString('access_token');

      if (token == null || token.isEmpty) {
        emit(BookingError("جلسة المستخدم منتهية، يرجى تسجيل الدخول مجدداً"));
        return;
      }

      final successMessage = await repository.bookApartment(
        apartmentName: apartmentName,
        startDate: startDate,
        endDate: endDate,
        token: token,
      );

      emit(BookingSuccess(successMessage));
    } catch (e) {
      emit(BookingError(e.toString().replaceAll("Exception: ", "")));
    }
  }
}