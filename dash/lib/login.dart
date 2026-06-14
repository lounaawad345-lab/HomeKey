import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/login_cubit.dart';
import 'bloc/login_state.dart';
import 'component/CustomButtonAuth.dart';
import 'component/CustomTextField.dart';
import 'component/waveBackGround.dart';
import 'package:http/http.dart'as http;

class login extends StatefulWidget {
  const login({super.key});
  @override
  State<login> createState() => loginState();
}
class loginState extends State<login> {

  TextEditingController number = TextEditingController();
  TextEditingController password = TextEditingController();
  GlobalKey<FormState>formstate = GlobalKey<FormState>();
  GlobalKey<ScaffoldState>ScaffoldKey=GlobalKey();
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginCubit,LoginState>(
        listener: (context,State){

          if(State is LoginSuccess){
            Navigator.of(context).pushNamed("adminpanel" );
          }
          else if(State is LoginFailure){
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(State.errorMessage)));
          }
        },
        builder: (context,State)=>Scaffold(
            body:Stack(children: [
              waveBackGround(),
              Container(
                  padding:EdgeInsets.all(20),
                  child: ListView(children: [
                    waveBackGround(),
                    Form(
                        key: formstate,
                        child: Column(
                          crossAxisAlignment:CrossAxisAlignment.start ,
                          children: [
                            Container(height: 50),
                            Container(height: 10),
                            Center(child: Text("Login",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 30))),
                            Container(height: 100),
                            CustomTextField(
                              isPassword:false,
                              hinttext: "phone",myController: number,validator: (val){
                              if(val==null||val.trim().isEmpty) {
                                return "can't to be empty!";
                              }
                            }, ),
                            Container(height: 20),
                            // Text("Password",style: TextStyle(fontWeight: FontWeight.bold,fontSize:25 ),),
                            CustomTextField(
                              isPassword: true,
                              hinttext: " password",myController: password,validator: (val){
                              if(val==null||val.trim().isEmpty) {
                                return "can't to be empty!";
                              }
                            },
                            ),

                            Container(height: 10),
                            Container(
                              alignment: Alignment.topRight,
                              // child: Text("forgot password?",style: TextStyle(color: Colors.grey.shade900),),
                            ),
                          ],
                        )),
                    Container(height: 300),
                    State is LoginSuccess?CircularProgressIndicator(): CustomButtonAuth(title: "login",onpressed: () {
                      if (formstate.currentState!.validate()) {
                        BlocProvider.of<LoginCubit>(context).userLogin(phone: number.text, password: password.text);                        print("valid");
                      }
                      else{
                        print("Not valid!");
                      }
                    }),
                    Container(height: 30),
                    InkWell(
                        onTap:(){
                          Navigator.of(context).pushReplacementNamed("Signup");},
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                           // Text("Don't have an account?"),
                            //Text("Register",style: TextStyle(color: Colors.orange),)
                          ],)
                    )
                  ])
              )]
            )
        ));
  }
}

