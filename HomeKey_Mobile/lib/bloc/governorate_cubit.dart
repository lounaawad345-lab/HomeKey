import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/Repository/GovernorateRepository.dart';
import 'governorate_state.dart';

class GovernorateCubit extends Cubit<GovernorateState> {
  final GovernorateRepository repository;

  GovernorateCubit(this.repository) : super(GovernorateInitial());

  void getGovernorates() async {
    emit(GovernorateLoading());
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('access_token');

      if (token == null || token.isEmpty) {
        emit(GovernorateError("انتهت الجلسة، يرجى تسجيل الدخول"));
        return;
      }
      final data = await repository.getAllGovernorates(token);
      emit(GovernorateSuccess(data));
    } catch (e) {
      emit(GovernorateError("حدث خطأ أثناء جلب البيانات"));
    }
  }
}