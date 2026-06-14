import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 1. استيراد المكتبة
import '../Basic/dio_factory.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginInitial());

  final Dio _dio = DioFactory.getDio();


  Future<void> login({required String phone, required String password}) async {
    emit(LoginLoading());
    try {
      var data = FormData.fromMap({
        'phone': phone,
        'password': password,
      });

      var response = await _dio.post(
        'login',
        data: data,
      );

      if (response.statusCode == 200) {
        String token = response.data['token'];
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', token);
        emit(LoginSuccess(response.data));
      } else {
        emit(LoginFailure("Login error: ${response.statusMessage}"));
      }
    } on DioException catch (e) {
      String errorMessage = "An error occurred";
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ?? "Login failed";
      }
      emit(LoginFailure(errorMessage));
    } catch (e) {
      emit(LoginFailure("Unexpected error: ${e.toString()}"));
    }
  }
}