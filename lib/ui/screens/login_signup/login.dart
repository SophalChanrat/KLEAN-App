import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';
import 'package:klean_app/ui/widgets/actions/sign_in_with.dart';
import 'package:klean_app/ui/widgets/inputs/text_field.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  bool? isCheck = false;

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
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Welcome Back", style: KleanTextStyles.heading),
            SizedBox(height: 2),
            Text(
              "Sign in to your account",
              style: KleanTextStyles.label.copyWith(
                color: KleanColors.textSecondary,
              ),
            ),
            SizedBox(height: 20),
            Form(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Checkbox(
                      checkColor: KleanColors.primary,
                      fillColor: WidgetStateProperty.all(KleanColors.textWhite),
                      value: isCheck,
                      onChanged: (bool? value) {
                        setState(() {
                          isCheck = value;
                        });
                      },
                      side: BorderSide(
                        color: KleanColors.textSecondary,
                        width: 1.5,
                      ),
                    ),
                    Text("Remember me", style: KleanTextStyles.label),
                  ],
                ),
                Text("Forget Password"),
              ],
            ),
            SizedBox(height: 8),
            AppButton(text: "Log in", onPressed: () {}),
            SizedBox(height: 15),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don't have an account?"),
                  AppButton(
                    text: "Sign up",
                    onPressed: () {},
                    type: ButtonType.text,
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Divider(
                    color: KleanColors.textSecondary,
                    thickness: 1,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    "or continue with",
                    style: KleanTextStyles.label.copyWith(
                      color: KleanColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: Divider(
                    color: KleanColors.textSecondary,
                    thickness: 1,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20,),
            SignInWith(label: "Sign in with Google", onPressed: (){}, icon: FontAwesomeIcons.google),
            SizedBox(height: 20),
            SignInWith(label: "Sign in with Facebook", onPressed: (){}, icon: FontAwesomeIcons.facebook,)
          ],
        ),
      ),
    );
  }
}
