import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/Repository/FilterRepository.dart';
import 'filter_state.dart';

class FilterCubit extends Cubit<FilterState> {
  final FilterRepository repository;

  FilterCubit(this.repository) : super(FilterInitial());

  Future<void> fetchFilteredApartmentsByPrice({required String price}) async {
    emit(FilterLoading());
    try {
      final token = await _getToken();
      if (token == null) return;

      final apartments = await repository.getFilteredByPrice(price: price, token: token);
      emit(FilterSuccess(apartments));
    } catch (e) {
      emit(FilterError(e.toString().replaceAll("Exception: ", "")));
    }
  }

  Future<void> fetchFilteredApartmentsByGovernorate({required String governorateId}) async {
    emit(FilterLoading());
    try {
      final token = await _getToken();
      if (token == null) return;

      final apartments = await repository.getFilteredByGovernorate(
        governorateId: governorateId,
        token: token,
      );
      emit(FilterSuccess(apartments));
    } catch (e) {
      emit(FilterError(e.toString().replaceAll("Exception: ", "")));
    }
  }

  Future<void> fetchFilteredByRooms({required String roomsCount}) async {
    emit(FilterLoading());
    try {
      final token = await _getToken();
      if (token == null) return;

      final apartments = await repository.getFilteredByRooms(
          rooms: roomsCount,
          token: token
      );
      emit(FilterSuccess(apartments));
    } catch (e) {
      emit(FilterError(e.toString().replaceAll("Exception: ", "")));
    }
  }

  Future<void> fetchFilteredByCity({required String cityId}) async {
    emit(FilterLoading());
    try {
      final token = await _getToken();
      if (token == null) return;

      final apartments = await repository.getFilteredByCity(
        cityId: cityId,
        token: token,
      );
      emit(FilterSuccess(apartments));
    } catch (e) {
      emit(FilterError(e.toString().replaceAll("Exception: ", "")));
    }
  }

  Future<String?> _getToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('token') ?? prefs.getString('access_token');
    if (token == null || token.isEmpty) {
      emit(FilterError("انتهت الجلسة، يرجى تسجيل الدخول مجدداً"));
      return null;
    }
    return token;
  }

  void clearFilter() => emit(FilterInitial());
}