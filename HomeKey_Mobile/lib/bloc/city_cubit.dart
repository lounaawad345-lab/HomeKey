import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/Repository/CityRepository.dart';
import 'city_state.dart';


class CityCubit extends Cubit<CityStates> {
  final CityRepository repository;

  CityCubit(this.repository) : super(CityInitial());

  void fetchCities(int govId) async {
    emit(CityLoading());
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token') ?? prefs.getString('access_token');

      if (token == null || token.isEmpty) {
        emit(CityError("انتهت الجلسة، يرجى تسجيل الدخول"));
        return;
      }

      List<dynamic> cities;

      if (govId == 0) {
        cities = await repository.getAllCitiesCompletely(token);
      } else {
        cities = await repository.getCitiesByGovernorate(govId, token);
      }

      print("Cities count: ${cities.length}");
      emit(CitySuccess(cities));
    } catch (e) {
      print("Cubit Error: $e");
      emit(CityError("فشل في جلب المدن، حاول مرة أخرى"));
    }
  }

  void reset() => emit(CityInitial());
}




























/*class CityCubit extends Cubit<CityStates> {
  final CityRepository repository;

  CityCubit(this.repository) : super(CityInitial());
  void fetchCities(int govId) async {
    emit(CityLoading());
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('access_token');

      if (token == null || token.isEmpty) {
        emit(CityError("انتهت الجلسة، يرجى تسجيل الدخول"));
        return;
      }
      final cities = await repository.getCitiesByGovernorate(govId,token);
      print("Cities count for gov $govId: ${cities.length}"); // أضيفي هذا السطر
      emit(CitySuccess(cities));
    } catch (e) {
      emit(CityError("فشل في جلب المدن، حاول مرة أخرى"));
    }
  }

  void reset() => emit(CityInitial());
}*/