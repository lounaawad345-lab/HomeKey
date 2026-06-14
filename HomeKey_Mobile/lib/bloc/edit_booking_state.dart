abstract class EditBookingState {}

class EditBookingInitial extends EditBookingState {}

class EditBookingLoading extends EditBookingState {}

class EditBookingSuccess extends EditBookingState {
  final String message;
  EditBookingSuccess(this.message);
}

class EditBookingError extends EditBookingState {
  final String errorMessage;
  EditBookingError(this.errorMessage);
}