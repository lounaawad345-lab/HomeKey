abstract class CurrentBookingState {}

class CurrentBookingInitial extends CurrentBookingState {}

class CurrentBookingLoading extends CurrentBookingState {}

class CurrentBookingSuccess extends CurrentBookingState {
  final List<dynamic> currentBookings;
  CurrentBookingSuccess(this.currentBookings);
}

class CurrentBookingError extends CurrentBookingState {
  final String errorMessage;
  CurrentBookingError(this.errorMessage);
}