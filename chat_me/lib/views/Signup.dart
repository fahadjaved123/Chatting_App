import 'package:chat_me/Service/Auth.dart';
import 'package:chat_me/views/Login.dart';
import 'package:flutter/material.dart';

class SignupView extends StatefulWidget {
  const SignupView({super.key});

  @override
  State<SignupView> createState() => _LoginViewState();
}

class _LoginViewState extends State<SignupView> {
  TextEditingController namecontroller = TextEditingController();
  TextEditingController emailcontroller = TextEditingController();
  TextEditingController passwordcontroller = TextEditingController();

  AuthService authService = AuthService();
  // void SignUP() {
  //   try {
  //     authService
  //         .signup(
  //             namecontroller.text.toString(),
  //             emailcontroller.text.toString(),
  //             passwordcontroller.text.toLowerCase())
  //         .then((value) {
  //       Navigator.push(
  //           context, MaterialPageRoute(builder: (context) => LoginView()));
  //     });
  //   } catch (e) {
  //     print(e.toString());
  //   }
  // }

  void SignUP() async {
    if (emailcontroller.text.isNotEmpty && passwordcontroller.text.isNotEmpty) {
      try {
        final result = await authService.signup(
          emailcontroller.text.toString(),
          passwordcontroller.text.toLowerCase(),
          namecontroller.text.toString(),
        );
        print(result);

        if (result.containsKey('success')) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => LoginView()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Signup failed: ${result}")),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: email is already used")),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please Enter your name , email and password ")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("SignUp Screen"),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.0),
        child: Column(
          children: [
            SizedBox(
              height: 15.0,
            ),
            Text("SignUp to URL Shorteren"),
            SizedBox(
              height: 15.0,
            ),
            TextField(
              controller: namecontroller,
              decoration: InputDecoration(
                hintText: "Enter your name",
              ),
            ),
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
                Text("All ready  have an account? "),
                SizedBox(
                  width: 10,
                ),
                GestureDetector(
                    onTap: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) => LoginView()));
                    },
                    child: Text(
                      'Login',
                      style: TextStyle(color: Colors.blue, fontSize: 16.0),
                    )),
              ],
            ),
            SizedBox(
              height: 15.0,
            ),
            ElevatedButton(
                onPressed: () {
                  SignUP();
                },
                child: Text("Signup")),
          ],
        ),
      ),
    );
  }
}
