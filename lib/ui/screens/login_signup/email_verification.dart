import 'dart:async';

import 'package:flutter/material.dart';
import 'package:klean_app/core/auth/auth_status.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/screens/login_signup/viewmodels/email_verification_viewmodel.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';
import 'package:provider/provider.dart';

class EmailVerificationScreen extends StatelessWidget {
  final String email;

  const EmailVerificationScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => EmailVerificationViewModel(),
      child: _EmailVerificationView(email: email),
    );
  }
}

class _EmailVerificationView extends StatefulWidget {
  final String email;

  const _EmailVerificationView({required this.email});

  @override
  State<_EmailVerificationView> createState() => _EmailVerificationViewState();
}

class _EmailVerificationViewState extends State<_EmailVerificationView> {
  Timer? _verificationTimer;
  bool _hasNavigatedToHome = false;
  bool _isResendInProgress = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startVerificationPolling();
    });
  }

  @override
  void dispose() {
    _verificationTimer?.cancel();
    super.dispose();
  }

  void _startVerificationPolling() {
    _verificationTimer?.cancel();

    _verificationTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _autoCheckVerification();
    });
  }

  Future<void> _autoCheckVerification() async {
    if (!mounted || _hasNavigatedToHome) {
      return;
    }

    final vm = context.read<EmailVerificationViewModel>();
    if (vm.isLoading) {
      return;
    }

    final isVerified = await vm.checkVerificationStatus(
      showNotVerifiedInfo: false,
    );

    if (!mounted || _hasNavigatedToHome || !isVerified) {
      return;
    }

    _hasNavigatedToHome = true;
    _verificationTimer?.cancel();
    // authStateChanges does not fire for a property change, so tell the guard
    // directly -- otherwise it still sees `unverified` and bounces us back.
    context.read<AuthStatusNotifier>().refresh();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Email verified successfully.')),
    );
    context.pushReplacement(AppRouter.home);
  }

  Future<void> _handleResendEmail(BuildContext context) async {
    if (_isResendInProgress) {
      return;
    }

    setState(() {
      _isResendInProgress = true;
    });

    final vm = context.read<EmailVerificationViewModel>();
    await vm.resendVerificationEmail();

    if (mounted) {
      setState(() {
        _isResendInProgress = false;
      });
    }

    if (!context.mounted) {
      return;
    }

    if (vm.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(vm.errorMessage!)));
      return;
    }

    if (vm.infoMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(vm.infoMessage!)));
    }
  }

  Future<void> _handleBackToLogin(BuildContext context) async {
    _verificationTimer?.cancel();

    final vm = context.read<EmailVerificationViewModel>();
    await vm.logout();

    if (!context.mounted) {
      return;
    }

    context.pushReplacement(AppRouter.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.mark_email_unread_outlined,
              size: 56,
              color: KleanColors.primary,
            ),
            const SizedBox(height: 16),
            const Text('Verify Your Email', style: KleanTextStyles.heading),
            const SizedBox(height: 8),
            Text(
              'We sent a verification link to:\n${widget.email}\n\nPlease open your inbox and verify your account before continuing.',
              style: KleanTextStyles.body.copyWith(
                color: KleanColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              text: _isResendInProgress
                  ? 'Sending verification email...'
                  : 'Resend Verification Email',
              onPressed: _isResendInProgress
                  ? () {}
                  : () => _handleResendEmail(context),
              type: ButtonType.secondary,
            ),
            const SizedBox(height: 12),
            AppButton(
              text: 'Back to Login',
              onPressed: () => _handleBackToLogin(context),
              type: ButtonType.text,
            ),
          ],
        ),
      ),
    );
  }
}
