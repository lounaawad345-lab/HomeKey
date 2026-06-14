import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/Repository/ApartmentRepository.dart';
import '../data/models/ApartmentModel.dart';
import 'add_apartment_state.dart';

class AddApartmentCubit extends Cubit<AddApartmentStates> {
  final ApartmentRepository repository;

  AddApartmentCubit(this.repository) : super(ApartmentInitial());

  Future<void> uploadApartment({
    required List<String> imagePaths,
    required String name,
    required String price,
    required String rooms,
    required String city_id,
    required String governorate_id,
    required String descreption,
    required String location,
  }) async {
    emit(AddApartmentLoading());

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('access_token');

      if (token == null || token.isEmpty) {
        emit(AddApartmentError("يجب تسجيل الدخول أولاً"));
        return;
      }

      final Map<String, dynamic> apartmentData = {
        'name': name,
        'price': price,
        'rooms': rooms,
        'city_id': city_id,
        'governorate_id': governorate_id,
        'description': descreption,
        'location': location,
      };


      final result = await repository.createApartment(
          imagePaths,
          apartmentData,
          token
      );
      String message = "";
      if (result is ApartmentModel) {
        message = "تم إضافة ${result.name} بنجاح";
      } else if (result is Map) {
        message = result['message'] ?? "تمت الإضافة بنجاح";
      }

      emit(AddApartmentSuccess( message));

    } catch (e) {
      emit(AddApartmentError(e.toString()));
    }
  }
}


















/*class AddApartmentCubit extends Cubit<AddApartmentState> {
  final ApartmentRepository repository;
  AddApartmentCubit(this.repository) : super(AddApartmentInitial());

  Future<void> submit(Map<String, dynamic> data, List<String> paths) async {
    emit(AddApartmentLoading());
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      // جربي 'token' بدلاً من 'access_token' إذا كان هو الاسم اللي استخدمتيه باللوجن
      final String? token = prefs.getString('token') ?? prefs.getString('access_token');

      if (token == null || token.isEmpty) {
        emit(AddApartmentError("Session expired, please login."));
        return;
      }

      final msg = await repository.addApartment(data, paths, token);

      // تأكدي إن msg هو نص، إذا كان الخادم يرجع Map جربي msg['message']
      emit(AddApartmentSuccess(msg.toString()));

    } catch (e) {
      print("Cubit Error: $e"); // هاد السطر عشان تشوفي الخطأ بالظبط بالكونسول
      emit(AddApartmentError(e.toString()));
    }
  }
}*/
