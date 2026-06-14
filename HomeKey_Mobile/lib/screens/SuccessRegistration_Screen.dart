import 'package:flutter/material.dart';
import 'package:project1/components/CustomButtonAuth.dart';

class SuccessRegistrationScreen extends StatelessWidget {
  const SuccessRegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.pink.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  color:Color(0xFFF8BBD0),
                  size: 100,
                ),
              ),
              const SizedBox(height: 40),

              const Text(
                "Success!",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFF8BBD0),//Colors.pink,
                ),
              ),
              const SizedBox(height: 15),

              Text(
                "Registration request submitted successfully.\nWaiting for admin approval.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 60),

              SizedBox(
                width: double.infinity,
                child: CustomButtonAuth(
                  onpressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil('login', (route) => false);
                  },
                  title:
                    "Back to Login",
                  ),
                ),

            ],
          ),
        ),
      ),
    );
  }
}