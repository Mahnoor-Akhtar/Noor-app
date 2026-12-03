import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../services/auth_service.dart';
import '../../levels/screens/level_map_screen.dart';
import '../models/auth_form_data.dart';
import '../widgets/cosmic_auth_backdrop.dart';
import '../widgets/cosmic_glass_card.dart';
import 'sign_in_screen.dart';

/// Noor Sign Up screen faithfully matching `Sign up.webp` in layout,
/// cosmic Islamic atmosphere, frosted glassmorphism card, and glow styling.
class NoorSignUpScreen extends StatefulWidget {
  const NoorSignUpScreen({
    super.key,
    this.onSubmit,
    this.onLoginTap,
  });

  /// Optional callback invoked instead of the default Firebase sign-up flow
  /// when provided (e.g. for custom overrides or widget testing).
  final ValueChanged<SignUpFormData>? onSubmit;

  /// Called when the user taps "Login" at the bottom of the card.
  final VoidCallback? onLoginTap;

  @override
  State<NoorSignUpScreen> createState() => _NoorSignUpScreenState();
}

class _NoorSignUpScreenState extends State<NoorSignUpScreen> {
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _inviteCodeController = TextEditingController();

  final AuthService _authService = AuthService();

  /// Tracks whether a Firebase sign-up request is currently in progress.
  bool isLoading = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _inviteCodeController.dispose();
    super.dispose();
  }

  /// Displays a themed SnackBar message for validation, success, or error feedback.
  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor:
              isError ? const Color(0xFF7A1238) : const Color(0xFF3E1478),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  /// Validates inputs, calls [AuthService.signUp], shows feedback, and navigates
  /// to [NoorLevelMapScreen] upon success.
  Future<void> _handleSubmit() async {
    if (isLoading) return;
    FocusScope.of(context).unfocus();

    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;
    final inviteCode = _inviteCodeController.text.trim();

    if (widget.onSubmit != null) {
      widget.onSubmit!(
        SignUpFormData(
          fullName: fullName,
          email: email,
          password: password,
          confirmPassword: confirmPassword,
          partnerInviteCode: inviteCode,
        ),
      );
      return;
    }

    // Basic client-side validation before calling Firebase.
    if (fullName.isEmpty) {
      _showSnackBar('Please enter your full name.', isError: true);
      return;
    }
    if (email.isEmpty) {
      _showSnackBar('Please enter your email address.', isError: true);
      return;
    }
    if (password.isEmpty) {
      _showSnackBar('Please enter a password.', isError: true);
      return;
    }
    if (password != confirmPassword) {
      _showSnackBar('Passwords do not match.', isError: true);
      return;
    }

    setState(() => isLoading = true);

    try {
      await _authService.signUp(
        fullName: fullName,
        email: email,
        password: password,
        partnerInviteCode: inviteCode,
      );

      if (!mounted) return;

      _showSnackBar('Account Created Successfully');

      // Navigate to the Main Level Screen once registration succeeds.
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (_, _, _) => NoorLevelMapScreen(userName: fullName),
          transitionsBuilder: (_, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } on FirebaseAuthException catch (e) {
      _showSnackBar(AuthService.getErrorMessage(e), isError: true);
    } catch (e) {
      _showSnackBar(AuthService.getErrorMessage(e), isError: true);
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _handleLoginTap() {
    if (isLoading) return;
    if (widget.onLoginTap != null) {
      widget.onLoginTap!();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const NoorSignInScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF08011A),
        resizeToAvoidBottomInset: true,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const CosmicAuthBackdrop(variant: CosmicAuthVariant.signUp),
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                final isCompact = h < 820;
                final topGap = (h * 0.14).clamp(24.0, 125.0);
                final bottomGap = (h * 0.025).clamp(12.0, 24.0);
                final horizontalMargin = math.max(w * 0.068, (w - 440) * 0.5);
                final fieldGap = (h * 0.010).clamp(6.0, 10.0);
                final fieldHeight = (h * 0.058).clamp(40.0, 46.0);
                final buttonHeight = (h * 0.062).clamp(44.0, 50.0);

                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.only(
                    left: horizontalMargin,
                    right: horizontalMargin,
                    top: topGap,
                    bottom: bottomGap,
                  ),
                  child: CosmicGlassCard(
                    padding: EdgeInsets.symmetric(
                      horizontal: (w * 0.052).clamp(16.0, 24.0),
                      vertical: (h * 0.020).clamp(12.0, 20.0),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CosmicAuthHeader(
                          title: 'Sign Up',
                          subtitle:
                              'Join Noor and stay accountable\non your Islamic journey',
                          compact: isCompact,
                        ),
                        SizedBox(height: fieldGap + 2),
                        CosmicTextField(
                          controller: _fullNameController,
                          hintText: 'Full Name',
                          prefixIcon: Icons.person,
                          keyboardType: TextInputType.name,
                          height: fieldHeight,
                        ),
                        SizedBox(height: fieldGap),
                        CosmicTextField(
                          controller: _emailController,
                          hintText: 'Email Address',
                          prefixIcon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          height: fieldHeight,
                        ),
                        SizedBox(height: fieldGap),
                        CosmicTextField(
                          controller: _passwordController,
                          hintText: 'Password',
                          prefixIcon: Icons.lock,
                          isPassword: true,
                          height: fieldHeight,
                        ),
                        SizedBox(height: fieldGap),
                        CosmicTextField(
                          controller: _confirmPasswordController,
                          hintText: 'Confirm Password',
                          prefixIcon: Icons.lock,
                          isPassword: true,
                          height: fieldHeight,
                        ),
                        SizedBox(height: fieldGap + 2),
                        // Disable the button and show a spinner while Firebase processes.
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            IgnorePointer(
                              ignoring: isLoading,
                              child: Opacity(
                                opacity: isLoading ? 0.5 : 1.0,
                                child: CosmicGlowButton(
                                  label: 'Create Account',
                                  onPressed: _handleSubmit,
                                  height: buttonHeight,
                                ),
                              ),
                            ),
                            if (isLoading)
                              const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: fieldGap),
                        CosmicTextField(
                          controller: _inviteCodeController,
                          hintText: "Enter Partner's Invite Code",
                          prefixIcon: Icons.link_rounded,
                          textInputAction: TextInputAction.done,
                          height: fieldHeight,
                        ),
                        SizedBox(height: fieldGap + 2),
                        CosmicAuthFooter(
                          prompt: 'Already have an account?',
                          actionLabel: 'Login',
                          onActionTap: _handleLoginTap,
                          compact: isCompact,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
