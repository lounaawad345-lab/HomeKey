import 'package:dash/AdminPanel.dart';
import 'package:dash/PendingUsersPage.dart';
import 'package:dash/Repository/user_repository.dart';
import 'package:dash/bloc/login_cubit.dart';
import 'package:dash/bloc/user_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'login.dart';
void main() {
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
      BlocProvider(create: (context)=>UserCubit(UserRepository())..fetchPendingUsers()),
      BlocProvider(create: (context)=>LoginCubit()),
      ],
      child: MaterialApp(
      debugShowCheckedModeBanner: false,
        home:login(),
        routes: {
        "login":(context)=>login(),
          "adminpanel":(context)=>AdminPanel(),

    }
      ) );
  }}
