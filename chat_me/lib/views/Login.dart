import 'package:chat_me/Service/Auth.dart';
import 'package:chat_me/views/GetAllusers.dart';
import 'package:chat_me/views/Home.dart';
import 'package:chat_me/views/Signup.dart';
import 'package:flutter/material.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  TextEditingController emailcontroller = TextEditingController();
  TextEditingController passwordcontroller = TextEditingController();
  AuthService authService = AuthService();

  void login() async {
    if (emailcontroller.text.isNotEmpty && passwordcontroller.text.isNotEmpty) {
      try {
        final result = await authService.Signin(
          emailcontroller.text.trim(),
          passwordcontroller.text.trim(),
        );
        print(result);

        if (result['success']) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => UserScreen()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Login failed: ${result['Error']}")),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: email and password is incorrected")),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Enter email and password")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Login Screen"),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.0),
        child: Column(
          children: [
            SizedBox(
              height: 15.0,
            ),
            Text("Well Come Back to Chat App"),
            SizedBox(
              height: 15.0,
            ),
            TextField(
              controller: emailcontroller,
              decoration: InputDecoration(
                hintText: "Enter your email",
              ),
            ),
            SizedBox(
              height: 15.0,
            ),
            TextField(
              controller: passwordcontroller,
              decoration: InputDecoration(
                hintText: "Enter your Password",
              ),
            ),
            SizedBox(
              height: 15.0,
            ),
            Row(
              children: [
                Text("Don't have any account? "),
                SizedBox(
                  width: 10.0,
                ),
                GestureDetector(
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => SignupView()));
                    },
                    child: Text(
                      'Signup',
                      style: TextStyle(color: Colors.blue, fontSize: 16.0),
                    )),
              ],
            ),
            SizedBox(
              height: 15.0,
            ),
            ElevatedButton(
                onPressed: () async {
                  login();
                },
                child: Text("Login")),
          ],
        ),
      ),
    );
  }
}
