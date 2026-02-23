import 'package:flutter/material.dart';
import 'package:klean_app/services/auth.dart';
import 'package:klean_app/ui/screens/home/home_screen.dart';
import 'package:klean_app/ui/screens/login_signup/login.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';
import 'package:klean_app/ui/widgets/inputs/text_field.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  final _auth = Auth();

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (_isLoading) {
      return;
    }

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _auth.signUpWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text,
        username: _usernameController.text,
      );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).maybePop();
          },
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
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text("Username", style: KleanTextStyles.body),
                  SizedBox(height: 5),
                  KleanTextField(
                    label: "Username",
                    controller: _usernameController,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final username = value?.trim() ?? "";
                      if (username.isEmpty) {
                        return "Username is required";
                      }
                      return null;
                    },
                  ),
                  Text("Email", style: KleanTextStyles.body),
                  SizedBox(height: 5),
                  KleanTextField(
                    label: "Email",
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final email = value?.trim() ?? "";
                      if (email.isEmpty) {
                        return "Email is required";
                      }
                      if (!email.contains("@")) {
                        return "Enter a valid email";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 6),
                  Text("Password", style: KleanTextStyles.body),
                  SizedBox(height: 5),
                  KleanTextField(
                    label: "Password",
                    isObscue: true,
                    controller: _passwordController,
                    textInputAction: TextInputAction.done,
                    validator: (value) {
                      final password = value ?? "";
                      if (password.isEmpty) {
                        return "Password is required";
                      }
                      if (password.length < 6) {
                        return "Password must be at least 6 characters";
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 15),
            AppButton(
              text: _isLoading ? "Creating account..." : "Register",
              onPressed: _handleSignup,
            ),
            SizedBox(height: 15),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Already have an account?"),
                  AppButton(
                    text: "Log In",
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const Login()),
                      );
                    },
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
