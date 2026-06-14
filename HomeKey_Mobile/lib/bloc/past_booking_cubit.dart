import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/Repository/PastBookingRepository.dart';
import 'past_booking_state.dart';

class PastBookingCubit extends Cubit<PastBookingState> {
  final PastBookingRepository repository;

  PastBookingCubit(this.repository) : super(PastBookingInitial());

  Future<void> getPastBookings() async {
    emit(PastBookingLoading());

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token') ?? prefs.getString('access_token') ?? prefs.getString('Token');

      if (token == null || token.isEmpty) {
        emit(PastBookingError("Session expired, please login again."));
        return;
      }

      final bookings = await repository.getPastBookings(token: token);
      emit(PastBookingSuccess(bookings));
    } catch (e) {
      emit(PastBookingError(e.toString().replaceAll("Exception: ", "")));
    }
  }
}