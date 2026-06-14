import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/sign_up_cubit.dart';
import '../bloc/sign_up_state.dart';
import '../components/CircleAvatar.dart';
import '../components/CustomButtonAuth.dart';
import '../components/CustomTextField.dart';
import 'SecondRegister_Screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => SignUpScreenState();
}

class SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController firstname = TextEditingController();
  final TextEditingController secondname = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController password = TextEditingController();
  final TextEditingController confirmpassword = TextEditingController();
  final GlobalKey<FormState> formstate = GlobalKey<FormState>();
  File? _image;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SignUpCubit, SignUpState>(
      builder: (context, state) => Scaffold(
        body: Container(
          padding: const EdgeInsets.all(20),
          child: ListView(
            children: [
              const SizedBox(height: 30),
              Center(
                child: Circleavatar(
                  onImageSelected: (File pickedImage) {
                    setState(() {
                      _image = pickedImage;
                    });
                  },
                ),
              ),
              Form(
                key: formstate,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 30),
                    const Center(
                      child: Text("Sign up", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 30)),
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      isPassword: false,
                      hinttext: "First Name",
                      myController: firstname,
                      validator: (val) => (val == null || val.trim().isEmpty) ? "can't be empty!" : null,
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      isPassword: false,
                      hinttext: "Last Name",
                      myController: secondname,
                      validator: (val) => (val == null || val.trim().isEmpty) ? "can't be empty!" : null,
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      isPassword: false,
                      hinttext: "Phone",
                      myController: phone,
                      validator: (val) => (val == null || val.trim().isEmpty) ? "can't be empty!" : null,
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      isPassword: true,
                      hinttext: "Password",
                      myController: password,
                      validator: (val) => (val == null || val.trim().isEmpty) ? "can't be empty!" : null,
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      isPassword: true,
                      hinttext: "Confirm Password",
                      myController: confirmpassword,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return "can't be empty!";
                        }
                        if (val != password.text) {
                          return "The password does not match";
                        }
                        return null;
                      },
                        ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              CustomButtonAuth(
                title: "Next",
                onpressed: () {
                  if (formstate.currentState!.validate()) {
                    if (_image == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Please choose a photo")),
                      );
                      return;
                    }

                    var cubit = context.read<SignUpCubit>();
                    cubit.userData.first_name = firstname.text;
                    cubit.userData.last_name = secondname.text;
                    cubit.userData.phone = phone.text;
                    cubit.userData.password = password.text;
                    cubit.userData.password_confirmation = confirmpassword.text;
                    cubit.userData.profile_picture = _image ;

                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SecondRegisterScreen()),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}