import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/Repository/ApartmentRepository.dart';
import 'edit_apartment_state.dart';

class EditApartmentCubit extends Cubit<EditApartmentState> {
  final ApartmentRepository repository;

  EditApartmentCubit(this.repository) : super(EditApartmentInitial());

  Future<void> update({
    required int id,
    required Map<String, dynamic> data,
    required List<String> paths,
  }) async {
    emit(EditApartmentLoading());
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('access_token');

      if (token == null || token.isEmpty) {
        emit(EditApartmentError("انتهت الجلسة، يرجى تسجيل الدخول مجدداً."));
        return;
      }

      final msg = await repository.editApartment(id, data, paths, token);

      emit(EditApartmentSuccess(msg));
    } catch (e) {
      emit(EditApartmentError(e.toString()));
    }
  }
}