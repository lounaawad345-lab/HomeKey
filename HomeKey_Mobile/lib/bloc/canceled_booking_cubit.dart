import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/Repository/CanceledBookingRepository.dart';
import 'canceled_booking_state.dart';

class CanceledBookingCubit extends Cubit<CanceledBookingState> {
  final CanceledBookingRepository repository;

  CanceledBookingCubit(this.repository) : super(CanceledBookingInitial());

  Future<void> getCanceledBookings() async {
    emit(CanceledBookingLoading());

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token') ?? prefs.getString('access_token') ?? prefs.getString('Token');

      if (token == null || token.isEmpty) {
        emit(CanceledBookingError("Session expired, please login again."));
        return;
      }

      final bookings = await repository.getCanceledBookings(token: token);
      emit(CanceledBookingSuccess(bookings));
    } catch (e) {
      emit(CanceledBookingError(e.toString().replaceAll("Exception: ", "")));
    }
  }
}