abstract class EditApartmentState {}

class EditApartmentInitial extends EditApartmentState {}
class EditApartmentLoading extends EditApartmentState {}
class EditApartmentSuccess extends EditApartmentState {
  final String message;
  EditApartmentSuccess(this.message);
}
class EditApartmentError extends EditApartmentState {
  final String error;
  EditApartmentError(this.error);
}