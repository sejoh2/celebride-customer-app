import 'package:celeb_ride/components/main_layout.dart';
import 'package:celeb_ride/components/my_button.dart';
import 'package:celeb_ride/components/my_text_field.dart';
import 'package:celeb_ride/helper/forgot_password.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SignInPage extends StatefulWidget {
  final Function()? onTap;
  const SignInPage({super.key, required this.onTap});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  //text editing controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final resetpassController = TextEditingController();

  bool isChecked = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    resetpassController.dispose();
    super.dispose();
  }

  void signInUser() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      Navigator.pop(context); // remove loading

      // Navigate to home/dashboard page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainLayout()),
      );
    } on FirebaseAuthException catch (e) {
      Navigator.pop(context); // remove loading
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Login Failed"),
          content: Text(e.message ?? 'An error occurred'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.grey.shade400,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: Colors.grey.shade400,
              height: screenHeight * 0.25,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Celeb',
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.w500),
                  ),

                  Image.asset(
                    'lib/images/download__2_-removebg-preview.png',
                    width: 32,
                    height: 32,
                  ),

                  const Text(
                    'ide',
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

            Container(
              height: screenHeight * 0.75,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 40),

                    Text(
                      'Welcome back to CelebRide🙂',
                      style: TextStyle(fontSize: 24),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      'You\'ve been missed!',
                      style: TextStyle(fontSize: 24),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 30),

                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Text('Email'),
                    ),
                    MyTextField(
                      controller: emailController,
                      hintText: 'Enter Email',
                      prefixIcon: Icon(Icons.mail, color: Colors.grey[500]),
                      obscureText: false,
                    ),

                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Text('Password'),
                    ),
                    MyTextField(
                      controller: passwordController,
                      hintText: 'Enter Password',
                      prefixIcon: Icon(Icons.lock, color: Colors.grey[500]),
                      obscureText: true,
                    ),

                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: isChecked,
                              onChanged: (bool? value) {
                                setState(() {
                                  isChecked = value ?? false;
                                });
                              },
                              activeColor: Colors.black,
                            ),

                            Text('Remember me'),
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text('Reset Password'),
                                content: TextField(
                                  controller:
                                      resetpassController, // 👈 Use your defined controller
                                  decoration: InputDecoration(
                                    hintText: 'Enter your email',
                                  ),
                                  keyboardType: TextInputType.emailAddress,
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    child: Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      final email = resetpassController.text
                                          .trim();
                                      Navigator.of(context).pop();
                                      if (email.isNotEmpty) {
                                        sendPasswordResetEmail(context, email);
                                      }
                                    },
                                    child: Text('Send'),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: const Text(
                            'Forgot Password?',
                            style: TextStyle(color: Colors.blue),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    MyButton(text: 'Sign In', onTap: signInUser),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            'or',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 40),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.grey.shade400,
                              style: BorderStyle.solid,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Image.asset('lib/images/google.png', height: 40),
                              const SizedBox(width: 5),
                              Text('Google'),
                            ],
                          ),
                        ),

                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 40),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.grey.shade400,
                              style: BorderStyle.solid,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Image.asset('lib/images/apple.png', height: 40),

                              const SizedBox(width: 5),
                              Text('Apple'),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Don\'t have an account?'),
                        const SizedBox(width: 5),
                        GestureDetector(
                          onTap: widget.onTap,
                          child: Text(
                            'Register.',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
