import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/Repository/BookingCancelRepository.dart';
import 'cancel_booking_state.dart';

class CancelBookingCubit extends Cubit<CancelBookingState> {
  final BookingCancelRepository repository;

  CancelBookingCubit(this.repository) : super(CancelBookingInitial());

  Future<void> cancelBooking({required int bookingId}) async {
    emit(CancelBookingLoading());

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token') ?? prefs.getString('access_token') ?? prefs.getString('Token');

      if (token == null || token.isEmpty) {
        emit(CancelBookingError("Session expired, please login again."));
        return;
      }

      final successMessage = await repository.cancelBooking(
        token: token,
        bookingId: bookingId,
      );

      emit(CancelBookingSuccess(successMessage));
    } catch (e) {
      emit(CancelBookingError(e.toString().replaceAll("Exception: ", "")));
    }
  }
}