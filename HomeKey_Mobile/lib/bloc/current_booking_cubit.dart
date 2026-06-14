import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/Repository/CurrentBookingRepository.dart';
import 'current_booking_state.dart';

class CurrentBookingCubit extends Cubit<CurrentBookingState> {
  final CurrentBookingRepository repository;

  CurrentBookingCubit(this.repository) : super(CurrentBookingInitial());

  Future<void> getCurrentBookings() async {
    emit(CurrentBookingLoading());

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token') ?? prefs.getString('access_token') ?? prefs.getString('Token');

      if (token == null || token.isEmpty) {
        emit(CurrentBookingError("Session expired, please login again."));
        return;
      }

      final bookings = await repository.getCurrentBookings(token: token);
      emit(CurrentBookingSuccess(bookings));
    } catch (e) {
      emit(CurrentBookingError(e.toString().replaceAll("Exception: ", "")));
    }
  }
}