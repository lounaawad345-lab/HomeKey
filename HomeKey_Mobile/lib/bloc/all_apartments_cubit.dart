import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/Repository/ApartmentRepository.dart';
import 'all_apartments_state.dart';

class AllApartmentsCubit extends Cubit<ApartmentState> {
  final ApartmentRepository repository;

  AllApartmentsCubit(this.repository) : super(ApartmentInitial());

  Future<void> getApartments() async {
    emit(ApartmentLoading());
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('access_token');

      if (token == null || token.isEmpty) {
        emit(ApartmentError("Session expired. Please log in again."));
        return;
      }

      final apartments = await repository.fetchAllApartments(token);

      if (apartments.isEmpty) {
        emit(ApartmentError("لا توجد شقق متاحة حالياً"));
      } else {
        emit(ApartmentSuccess(apartments));
      }

    } catch (e) {
      emit(ApartmentError("حدث خطأ: ${e.toString()}"));
    }
  }
}