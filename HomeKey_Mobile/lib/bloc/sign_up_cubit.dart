import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:project1/bloc/sign_up_state.dart';
import '../Basic/dio_factory.dart';
import '../data/models/register_model.dart';

class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit() : super(SignUpInitial());

  SignUpModel userData = SignUpModel();
  final Dio _dio = DioFactory.getDio();

  Future<void> submitRegistration() async {
    emit(SignUpLoading());
    try {
      if (userData.profile_picture == null || userData.identity_picture == null) {
        emit(SignUpFailure("Please select both profile and identity images"));
        return;
      }

      FormData formData = FormData.fromMap({
        'first_name': userData.first_name,
        'last_name': userData.last_name,
        'phone': userData.phone,
        'password': userData.password,
        'password_confirmation': userData.password_confirmation,
        'role': userData.role,
        'birthday': userData.birthday,
        'profile_picture': await MultipartFile.fromFile(
            userData.profile_picture!.path, filename: 'profile.jpg'),
        'identity_picture': await MultipartFile.fromFile(
            userData.identity_picture!.path, filename: 'identity.jpg'),
      });

      var response = await _dio.post('register', data: formData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        emit(SignUpSuccess(response.data['message'] ?? "Account Created!"));
      } else {
        emit(SignUpFailure("Server error: ${response.statusCode}"));
      }

    } on DioException catch (e) {
      String errorMsg = "Registration failed";
      if (e.response != null && e.response!.data != null) {
        errorMsg = e.response!.data['message'] ?? e.response!.data.toString();
      } else if (e.type == DioExceptionType.connectionTimeout) {
        errorMsg = "Connection timeout. Check your Server/IP.";
      }
      emit(SignUpFailure(errorMsg));
    } catch (e) {
      emit(SignUpFailure("An unexpected error occurred: ${e.toString()}"));
    }
  }
}