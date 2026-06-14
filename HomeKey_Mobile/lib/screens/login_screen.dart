import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/login_cubit.dart';
import '../bloc/login_state.dart';
import '../bloc/theme_cubit.dart';
import '../components/CustomButtonAuth.dart';
import '../components/CustomTextField.dart';

class login extends StatefulWidget {
  const login({super.key});
  @override
  State<login> createState() => loginState();
}

class loginState extends State<login> {
  TextEditingController number = TextEditingController();
  TextEditingController password = TextEditingController();
  GlobalKey<FormState> formstate = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    return BlocConsumer<LoginCubit, LoginState>(
      listener: (context, state) {
        if (state is LoginSuccess) {
          Navigator.of(context).pushNamedAndRemoveUntil("home",(route)=>false);
        } else if (state is LoginFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) => Scaffold(
        body: Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              child: ListView(
                children: [
                  Form(
                    key: formstate,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 60),
                        Center(
                          child: Text(
                            "Login",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 35,
                            ),
                          ),
                        ),
                        const SizedBox(height: 80),
                        CustomTextField(
                          isPassword: false,
                          hinttext: "Phone Number",
                          myController: number,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return "Phone can't be empty!";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 25),
                        CustomTextField(
                          isPassword: true,
                          hinttext: "Password",
                          myController: password,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return "Password can't be empty!";
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 50),

                  state is LoginLoading
                      ? const Center(child: CircularProgressIndicator(color:Colors.pink))
                      : CustomButtonAuth(
                    title: "Login",
                    onpressed: () {
                      if (formstate.currentState!.validate()) {
                        context.read<LoginCubit>().login(
                          phone: number.text,
                          password: password.text,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 30),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).pushNamed("Signup");
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don't have an account? "),
                        Text(
                          "Register",
                          style: TextStyle(
                            color: Colors.pink.shade200,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}