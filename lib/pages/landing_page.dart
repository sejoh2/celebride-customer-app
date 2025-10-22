import 'package:celeb_ride/components/my_button.dart';
import 'package:flutter/material.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.deepOrange.shade400,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: screenHeight * 0.85,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Celeb',
                    style: TextStyle(fontSize: 64, fontWeight: FontWeight.w500),
                  ),

                  Image.asset(
                    'lib/images/download__2_-removebg-preview.png',
                    width: 62,
                    height: 62,
                  ),

                  const Text(
                    'ide',
                    style: TextStyle(fontSize: 64, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: MyButton(
                text: 'Get Started',
                onTap: () {
                  Navigator.pushReplacementNamed(context, '/SigninPage');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
