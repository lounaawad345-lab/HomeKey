import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Basic/dio_factory.dart';
import '../data/services/AuthService.dart';
import 'logout_state.dart';

class LogoutCubit extends Cubit<LogoutState> {
  LogoutCubit(AuthService authService) : super(LogoutInitial());

  final Dio _dio = DioFactory.getDio();

  Future<void> logout() async {
    emit(LogoutLoading());
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      if (token == null || token.isEmpty) {
        emit(LogoutFailure("No token found, please login again."));
        return;
      }

      var response = await _dio.delete(
        'logout',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        await prefs.remove('access_token');
        emit(LogoutSuccess(response.data['message']));
      } else {
        emit(LogoutFailure("Logout error: ${response.statusMessage}"));
      }
    } on DioException catch (e) {
      String errorMessage = "An error occurred during logout";
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ?? "Logout failed";
      }
      emit(LogoutFailure(errorMessage));
    } catch (e) {
      emit(LogoutFailure("Unexpected error: ${e.toString()}"));
    }
  }
}