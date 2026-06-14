import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:project1/bloc/sign_up_state.dart';
import 'package:project1/components/CustomButtonAuth.dart';
import '../bloc/sign_up_cubit.dart';
import 'SuccessRegistration_Screen.dart';

class SecondRegisterScreen extends StatefulWidget {
  const SecondRegisterScreen({super.key});

  @override
  State<SecondRegisterScreen> createState() => _SecondRegisterScreenState();
}

class _SecondRegisterScreenState extends State<SecondRegisterScreen> {
  File? _idImage;
  String? selectedRole;
  final TextEditingController birthdayController = TextEditingController();

  final outlineBorderStyle = OutlineInputBorder(
    borderRadius: BorderRadius.circular(30.0),
    borderSide: const BorderSide(color: Colors.pink, width: 1.5),
  );

  Future<void> _pickIdImage() async {
    final XFile? pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _idImage = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Complete Registration", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: BlocConsumer<SignUpCubit, SignUpState>(
        listener: (context, state) {
          if (state is SignUpSuccess) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const SuccessRegistrationScreen()),
            );
          }
          if (state is SignUpFailure) {
            // ملاحظة: تأكد إذا كان اسمها SignUpError أو SignUpFailure في ملف الـ State الخاص بك
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          var cubit = context.read<SignUpCubit>();

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const Text("Upload ID Card Photo", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 15),

                  GestureDetector(
                    onTap: _pickIdImage,
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.pink.shade200, width: 1.5),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(50),
                        child: _idImage == null
                            ? const Icon(Icons.add_a_photo, size: 50, color: Colors.pink)
                            : Image.file(_idImage!, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  TextFormField(
                    controller: birthdayController,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: "Birthday (YYYY-MM-DD)",
                      suffixIcon: const Icon(Icons.calendar_today, color: Colors.pink),
                      enabledBorder: outlineBorderStyle,
                      focusedBorder: outlineBorderStyle.copyWith(
                        borderSide: const BorderSide(color: Colors.pink, width: 2.0),
                      ),
                    ),
                    onTap: () async {
                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime(2005),
                        firstDate: DateTime(1950),
                        lastDate: DateTime.now(),
                      );
                      if (pickedDate != null) {
                        birthdayController.text = "${pickedDate.year}-${pickedDate.month}-${pickedDate.day}";
                      }
                    },
                  ),
                  const SizedBox(height: 25),

                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: "Role",
                      enabledBorder: outlineBorderStyle,
                      focusedBorder: outlineBorderStyle,
                    ),
                    items: const [
                      DropdownMenuItem(value: "tenant", child: Text("Tenant")),
                      DropdownMenuItem(value: "owner", child: Text("owner")),
                    ],
                    onChanged: (val) => selectedRole = val,
                  ),
                  const SizedBox(height: 40),

                  state is SignUpLoading
                      ? const CircularProgressIndicator(color: Colors.pink)
                      : SizedBox(
                    width: double.infinity,
                    child: CustomButtonAuth(
                      title: 'Register Now',
                      onpressed: () {
                        if (_idImage != null && selectedRole != null && birthdayController.text.isNotEmpty) {
                          cubit.userData.identity_picture = _idImage;
                          cubit.userData.birthday = birthdayController.text;
                          cubit.userData.role = selectedRole;
                          cubit.submitRegistration();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Please complete all fields")),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}