import 'dart:io';

class SignUpModel {
  String? first_name, last_name, phone, password,password_confirmation, role, birthday;
  File? profile_picture;
  File? identity_picture;

  SignUpModel({
    this.first_name, this.last_name, this.phone,
    this.password, this.role, this.birthday,
    this.profile_picture, this.identity_picture,
  });
}