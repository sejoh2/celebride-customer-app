import 'package:celeb_ride/components/main_layout.dart';
import 'package:celeb_ride/components/my_button.dart';
import 'package:celeb_ride/components/my_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SignUpPage extends StatefulWidget {
  final Function()? onTap;
  const SignUpPage({super.key, required this.onTap});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  //text editing controllers
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmpwController = TextEditingController();

  bool isChecked = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmpwController.dispose();
    super.dispose();
  }

  void signUpUser() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );
    if (passwordController.text != confirmpwController.text) {
      Navigator.pop(context); // remove loading
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("Error"),
          content: Text("Passwords do not match"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("OK"),
            ),
          ],
        ),
      );
      return;
    }

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text
            .trim(), // rename this to emailController for clarity
        password: passwordController.text.trim(),
      );

      // Set the display name after creating the user
      await FirebaseAuth.instance.currentUser!.updateDisplayName(
        nameController.text.trim(),
      );

      // 👇 Add this line to store the phone number in photoURL
      await FirebaseAuth.instance.currentUser!.updatePhotoURL(
        phoneController.text.trim(),
      );

      // OPTIONAL: Reload the user to ensure displayName is updated
      await FirebaseAuth.instance.currentUser!.reload();

      Navigator.pop(context); // remove loading

      // Navigate to next page after successful sign up
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const MainLayout()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      Navigator.pop(context); // remove loading
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("Sign Up Failed"),
          content: Text(e.message ?? "An error occurred"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("OK"),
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              color: Colors.grey.shade400,
              height: screenHeight * 0.15,
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Celeb',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    Image.asset(
                      'lib/images/download__2_-removebg-preview.png',
                      width: 32,
                      height: 32,
                    ),

                    const Text(
                      'ide',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Container(
              height: screenHeight * 0.85,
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
                    const SizedBox(height: 8),

                    Text(
                      'Welcome to CelebRide🙂',
                      style: TextStyle(fontSize: 24),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      'Lets Create an account for you!',
                      style: TextStyle(fontSize: 24),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Text('Name'),
                    ),
                    MyTextField(
                      controller: nameController,
                      hintText: 'Enter full name',
                      prefixIcon: Icon(Icons.person, color: Colors.grey[500]),
                      obscureText: false,
                    ),

                    const SizedBox(height: 8),

                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Text('Phone Number'),
                    ),
                    MyTextField(
                      controller: phoneController,
                      hintText: 'Enter phone',
                      prefixIcon: Icon(Icons.phone, color: Colors.grey[500]),
                      obscureText: false,
                    ),

                    const SizedBox(height: 8),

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

                    const SizedBox(height: 8),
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
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Text('Confirm Password'),
                    ),
                    MyTextField(
                      controller: confirmpwController,
                      hintText: 'Enter Confirm Password',
                      prefixIcon: Icon(Icons.lock, color: Colors.grey[500]),
                      obscureText: true,
                    ),

                    const SizedBox(height: 5),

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

                    const SizedBox(height: 10),

                    MyButton(text: 'Sign Up', onTap: signUpUser),

                    const SizedBox(height: 5),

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

                    const SizedBox(height: 5),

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

                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Already have an account?'),
                        const SizedBox(width: 5),
                        GestureDetector(
                          onTap: widget.onTap,
                          child: Text(
                            'LogIn.',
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
