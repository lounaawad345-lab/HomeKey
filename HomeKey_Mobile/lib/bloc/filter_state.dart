import '../data/models/ApartmentModel.dart';

abstract class FilterState {}

class FilterInitial extends FilterState {}

class FilterLoading extends FilterState {}

class FilterSuccess extends FilterState {
  final List<ApartmentModel> apartments;
  FilterSuccess(this.apartments);
}

class FilterError extends FilterState {
  final String errorMessage;
  FilterError(this.errorMessage);
}