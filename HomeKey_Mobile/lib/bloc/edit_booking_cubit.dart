import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/Repository/BookingModifyRepository.dart';
import 'edit_booking_state.dart';

class EditBookingCubit extends Cubit<EditBookingState> {
  final BookingModifyRepository repository;

  EditBookingCubit(this.repository) : super(EditBookingInitial());

  Future<void> updateBooking({
    required int bookingId,
    required String startDate,
    required String endDate,
  }) async {
    emit(EditBookingLoading());

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token') ?? prefs.getString('access_token') ?? prefs.getString('Token');

      if (token == null || token.isEmpty) {
        emit(EditBookingError("Session expired, please login again."));
        return;
      }

      final successMessage = await repository.modifyBooking(
        token: token,
        bookingId: bookingId,
        startDate: startDate,
        endDate: endDate,
      );

      emit(EditBookingSuccess(successMessage));
    } catch (e) {
      emit(EditBookingError(e.toString().replaceAll("Exception: ", "")));
    }
  }
}