import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:klean_app/ui/screens/home/home_screen.dart';
import 'package:klean_app/ui/screens/login_signup/email_verification.dart';
import 'package:klean_app/ui/screens/login_signup/signup.dart';
import 'package:klean_app/ui/screens/login_signup/viewmodels/login_viewmodel.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';
import 'package:klean_app/ui/widgets/actions/sign_in_with.dart';
import 'package:klean_app/ui/widgets/inputs/text_field.dart';
import 'package:provider/provider.dart';

class Login extends StatelessWidget {
  const Login({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LoginViewModel(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  bool? isCheck = false;
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final vm = context.read<LoginViewModel>();
    if (vm.isLoading) {
      return;
    }

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    final success = await vm.loginWithEmail(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
      return;
    }

    if (vm.errorMessage != null && vm.errorMessage!.contains('verify your email')) {
      Navigator.of(context).push(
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

  Future<void> _handleGoogleSignIn() async {
    final vm = context.read<LoginViewModel>();
    final success = await vm.loginWithGoogle();

    if (!mounted) {
      return;
    }

    if (success) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
      return;
    }

    if (vm.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage!)),
      );
    }
  }

  Future<void> _handleFacebookSignIn() async {
    final vm = context.read<LoginViewModel>();
    final success = await vm.loginWithFacebook();

    if (!mounted) {
      return;
    }

    if (success) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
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
    return Consumer<LoginViewModel>(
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
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          checkColor: KleanColors.primary,
                          fillColor:
                              WidgetStateProperty.all(KleanColors.textWhite),
                          value: isCheck,
                          onChanged: vm.isLoading
                              ? null
                              : (bool? value) {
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
                AppButton(
                  text: vm.isLoading ? "Logging in..." : "Log in",
                  onPressed: vm.isLoading ? () {} : _handleLogin,
                ),
                SizedBox(height: 15),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Don't have an account?"),
                      AppButton(
                        text: "Sign up",
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const Signup()),
                          );
                        },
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
                SizedBox(height: 20),
                SignInWith(
                  label: "Sign in with Google",
                  onPressed: vm.isLoading ? () {} : _handleGoogleSignIn,
                  iconWidget: Image.asset(
                    "assets/images/google.png",
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(height: 20),
                SignInWith(
                  label: "Sign in with Facebook",
                  onPressed: vm.isLoading ? () {} : _handleFacebookSignIn,
                  icon: FontAwesomeIcons.facebook,
                  iconColor: Color(0xFF1877F2),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
