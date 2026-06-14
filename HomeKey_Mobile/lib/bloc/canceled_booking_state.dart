abstract class CanceledBookingState {}

class CanceledBookingInitial extends CanceledBookingState {}

class CanceledBookingLoading extends CanceledBookingState {}

class CanceledBookingSuccess extends CanceledBookingState {
  final List<dynamic> canceledBookings;
  CanceledBookingSuccess(this.canceledBookings);
}

class CanceledBookingError extends CanceledBookingState {
  final String errorMessage;
  CanceledBookingError(this.errorMessage);
}