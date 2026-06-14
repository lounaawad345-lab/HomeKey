abstract class PastBookingState {}

class PastBookingInitial extends PastBookingState {}

class PastBookingLoading extends PastBookingState {}

class PastBookingSuccess extends PastBookingState {
  final List<dynamic> pastBookings;
  PastBookingSuccess(this.pastBookings);
}

class PastBookingError extends PastBookingState {
  final String errorMessage;
  PastBookingError(this.errorMessage);
}