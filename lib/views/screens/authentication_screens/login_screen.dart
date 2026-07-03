import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Login Your Account",
              style: GoogleFonts.getFont(
                'Lato',
                color: Color(0xFF0d120e),
                fontWeight: FontWeight.bold,
                fontSize: 23,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
