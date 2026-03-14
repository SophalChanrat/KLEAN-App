import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/login_signup/email_verification.dart';
import 'package:klean_app/ui/screens/login_signup/login.dart';
import 'package:klean_app/ui/screens/login_signup/viewmodels/signup_viewmodel.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';
import 'package:klean_app/ui/widgets/inputs/text_field.dart';
import 'package:provider/provider.dart';

class Signup extends StatelessWidget {
  const Signup({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SignupViewModel(),
      child: const _SignupView(),
    );
  }
}

class _SignupView extends StatefulWidget {
  const _SignupView();

  @override
  State<_SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<_SignupView> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    final vm = context.read<SignupViewModel>();
    if (vm.isLoading) {
      return;
    }

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    final success = await vm.signUpWithEmail(
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => EmailVerificationScreen(
            email: _emailController.text.trim(),
          ),
        ),
      );
      return;
    }

    if (vm.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SignupViewModel>(
      builder: (context, vm, _) {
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
                      Text("Fullname", style: KleanTextStyles.body),
                      SizedBox(height: 5),
                      KleanTextField(
                        label: "Fullname",
                        controller: _usernameController,
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          final username = value?.trim() ?? "";
                          if (username.isEmpty) {
                            return "Fullname is required";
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
                  text: vm.isLoading ? "Creating account..." : "Register",
                  onPressed: vm.isLoading ? () {} : _handleSignup,
                ),
                SizedBox(height: 15),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Already have an account?"),
                      AppButton(
                        text: "Log In",
                        onPressed: vm.isLoading
                            ? () {}
                            : () {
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
      },
    );
  }
}
