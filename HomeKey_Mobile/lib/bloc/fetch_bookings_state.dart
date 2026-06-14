import '../data/models/BookingModel.dart';


abstract class FetchBookingsState {}

class FetchBookingsInitial extends FetchBookingsState {}
class FetchBookingsLoading extends FetchBookingsState {}
class FetchBookingsSuccess extends FetchBookingsState {
  final List<BookingModel> bookings;
  FetchBookingsSuccess(this.bookings);
}
class FetchBookingsError extends FetchBookingsState {
  final String message;
  FetchBookingsError(this.message);
}