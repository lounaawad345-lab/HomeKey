import '../data/models/ApartmentModel.dart';

abstract class ApartmentState {}
class ApartmentInitial extends ApartmentState {}
class ApartmentLoading extends ApartmentState {}
class ApartmentSuccess extends ApartmentState {
  final List<ApartmentModel> apartments;
  ApartmentSuccess(this.apartments);
}
class ApartmentError extends ApartmentState {
  final String message;
  ApartmentError(this.message);
}