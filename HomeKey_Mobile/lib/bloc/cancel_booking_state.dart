abstract class CancelBookingState {}

class CancelBookingInitial extends CancelBookingState {}

class CancelBookingLoading extends CancelBookingState {}

class CancelBookingSuccess extends CancelBookingState {
  final String message;
  CancelBookingSuccess(this.message);
}

class CancelBookingError extends CancelBookingState {
  final String errorMessage;
  CancelBookingError(this.errorMessage);
}