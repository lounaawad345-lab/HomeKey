abstract class CityStates {}

class CityInitial extends CityStates {}
class CityLoading extends CityStates {}
class CitySuccess extends CityStates {
  final List<dynamic> cities;
  CitySuccess(this.cities);
}
class CityError extends CityStates {
  final String message;
  CityError(this.message);
}