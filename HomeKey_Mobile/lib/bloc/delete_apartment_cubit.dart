import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/Repository/ApartmentRepository.dart';
import 'delete_apartment_state.dart';

class DeleteApartmentCubit extends Cubit<DeleteApartmentState> {
  final ApartmentRepository repository;
  DeleteApartmentCubit(this.repository) : super(DeleteApartmentInitial());

  Future<void> delete(int id) async {
    emit(DeleteApartmentLoading());
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('access_token');

      final msg = await repository.deleteApartment(id, token!);
      emit(DeleteApartmentSuccess(msg));
    } catch (e) {
      emit(DeleteApartmentError(e.toString()));
    }
  }
}