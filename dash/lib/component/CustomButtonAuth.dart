import 'package:flutter/material.dart';
class CustomButtonAuth extends StatefulWidget {
  final String title;
  final void Function() onpressed;
  const CustomButtonAuth({super.key, required this.title, required this.onpressed});
  @override
  State<CustomButtonAuth> createState() => CustomButtonAuthState();
}
class CustomButtonAuthState extends State<CustomButtonAuth> {

  @override
  Widget build(BuildContext context) {
    return Container(
        child: MaterialButton(
          height: 40,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          color: Colors.pink.shade100,
          onPressed: widget.onpressed,
          child: Text(widget.title),
        ) );
  }}