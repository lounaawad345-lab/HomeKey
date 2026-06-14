import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginInitial());

  Future<void> userLogin({required String phone, required String password}) async {
    try {
      emit(LoginLoading());
      final response = await http.post(
        Uri.parse('http://192.168.1.5:8000/api/admin/login'),
        headers: {'Accept': 'application/json'},
        body: {
          'phone': phone,
          'password': password,
        },
      );
      final data = json.decode(response.body);
      if (response.statusCode == 200 && data['token'] != null) {
        final data = json.decode(response.body);
        final token = data['token'];
        final admin = data['admin'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token',data['token']);
        await prefs.setInt('admin_id', admin['id']);
        await prefs.setString('admin_name', '${admin['first_name']} ${admin['last_name']}');
        await prefs.setString('admin_phone', admin['phone']);
        await prefs.setString('admin_profile_picture', admin['profile_picture'] ?? '');

        emit(LoginSuccess());
      } else {
        final error = json.decode(response.body);
        emit(LoginFailure(error['message'] ?? 'Login failed'));
      }
    } catch (e) {
      emit(LoginFailure('something error'));
    }
  }
}