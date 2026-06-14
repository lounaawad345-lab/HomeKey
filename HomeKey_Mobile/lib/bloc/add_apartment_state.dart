abstract class AddApartmentStates {}

class ApartmentInitial extends AddApartmentStates {}
class AddApartmentLoading extends AddApartmentStates {}
class AddApartmentSuccess extends AddApartmentStates {
  final String message;
  AddApartmentSuccess(this.message);
}
class AddApartmentError extends AddApartmentStates {
  final String error;
  AddApartmentError(this.error);
}
