import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/Repository/BookingFetchRepository.dart';
import 'fetch_bookings_state.dart';

class FetchBookingsCubit extends Cubit<FetchBookingsState> {
  final BookingFetchRepository repository;

  FetchBookingsCubit(this.repository) : super(FetchBookingsInitial());

  Future<void> getMyBookings() async {
    emit(FetchBookingsLoading());
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token') ?? prefs.getString('access_token');

      if (token == null || token.isEmpty) {
        emit(FetchBookingsError("جلسة المستخدم منتهية، يرجى تسجيل الدخول"));
        return;
      }

      final bookingsList = await repository.getAllBookings(token: token);
      emit(FetchBookingsSuccess(bookingsList));
    } catch (e) {
      emit(FetchBookingsError(e.toString().replaceAll("Exception: ", "")));
    }
  }
}