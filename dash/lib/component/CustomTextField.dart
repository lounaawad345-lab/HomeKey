import 'package:flutter/material.dart';
class CustomTextField extends StatefulWidget {
  final String hinttext;
  final TextEditingController myController;
  //final bool ObscureText=true;
  final String? Function(String?)? validator;  const CustomTextField({super.key, required this.hinttext, required this.myController,  required this.validator, required this.isPassword});
  final bool isPassword;
  @override
  State<CustomTextField> createState() => CustomTextFieldState();
}
class CustomTextFieldState extends State<CustomTextField> {
  bool ObscureText=true;

  @override
  Widget build(BuildContext context) {

    return  TextFormField(
      validator: widget.validator,
      controller: widget.myController,

      obscureText :widget.isPassword? ObscureText:false,
      decoration: InputDecoration(
          suffixIcon:widget.isPassword? IconButton(
            icon: Icon(
              ObscureText? Icons.visibility : Icons.visibility_off,
            ),
            onPressed: (){
              setState(() {
                ObscureText=!ObscureText;
              });
            },
          ):null,

          hintText: widget.hinttext,
          hintStyle: TextStyle(color: Colors.grey),
          filled: true,
          //fillColor: Colors.grey,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(50),
            borderSide: BorderSide(color: Colors.pink.shade200),),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(50),
              borderSide: BorderSide(color: Colors.pink.shade200)
          )
      ),);









  }}