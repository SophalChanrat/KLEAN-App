import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';
import 'package:klean_app/ui/widgets/inputs/text_field.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {},
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Sign Up", style: KleanTextStyles.heading),
            SizedBox(height: 2),
            Text(
              "Create your account to start exploring nearby restaurants and personalized recommendations.",
              style: KleanTextStyles.label.copyWith(
                color: KleanColors.textSecondary,
              ),
            ),
            SizedBox(height: 20),
            Form(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text("Username", style: KleanTextStyles.body),
                  SizedBox(height: 5),
                  KleanTextField(label: "Username"),
                  Text("Email", style: KleanTextStyles.body),
                  SizedBox(height: 5),
                  KleanTextField(label: "Email"),
                  SizedBox(height: 6),
                  Text("Password", style: KleanTextStyles.body),
                  SizedBox(height: 5),
                  KleanTextField(label: "Password", isObscue: true),
                ],
              ),
            ),
            SizedBox(height: 15),
            AppButton(text: "Register", onPressed: () {}),
            SizedBox(height: 15),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Already have an account?"),
                  AppButton(
                    text: "Log In",
                    onPressed: () {},
                    type: ButtonType.text,
                  ),
                ],
              ),
            ),
            Spacer(),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 4, 
                runSpacing: 2,
                children: [
                  const Text("By continuing, you agree to our"),
                  AppButton(
                    text: "Terms of service",
                    onPressed: () {},
                    type: ButtonType.text,
                  ),
                  const Text("and"),
                  AppButton(
                    text: "Privacy Policy",
                    onPressed: () {},
                    type: ButtonType.text,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
