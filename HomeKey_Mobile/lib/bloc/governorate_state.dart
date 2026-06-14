abstract class GovernorateState {}

class GovernorateInitial extends GovernorateState {}
class GovernorateLoading extends GovernorateState {}
class GovernorateSuccess extends GovernorateState {
  final List<dynamic> governorates;
  GovernorateSuccess(this.governorates);
}
class GovernorateError extends GovernorateState {
  final String message;
  GovernorateError(this.message);
}