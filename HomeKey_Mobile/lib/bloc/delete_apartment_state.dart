abstract class DeleteApartmentState {}
class DeleteApartmentInitial extends DeleteApartmentState {}
class DeleteApartmentLoading extends DeleteApartmentState {}
class DeleteApartmentSuccess extends DeleteApartmentState {
  final String message;
  DeleteApartmentSuccess(this.message);
}
class DeleteApartmentError extends DeleteApartmentState {
  final String error;
  DeleteApartmentError(this.error);
}