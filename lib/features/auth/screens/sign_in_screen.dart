import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../services/auth_service.dart';
import '../../levels/screens/level_map_screen.dart';
import '../models/auth_form_data.dart';
import '../widgets/cosmic_auth_backdrop.dart';
import '../widgets/cosmic_glass_card.dart';
import 'sign_up_screen.dart';

/// Noor Sign In screen faithfully matching `Sign in.webp` in layout,
/// top Islamic scalloped arch, cosmic mosque/lantern atmosphere, and glow card.
class NoorSignInScreen extends StatefulWidget {
  const NoorSignInScreen({
    super.key,
    this.onSubmit,
    this.onSignUpTap,
  });

  /// Optional callback invoked instead of the default Firebase sign-in flow
  /// when provided (e.g. for custom overrides or widget testing).
  final ValueChanged<SignInFormData>? onSubmit;

  /// Called when the user taps "Sign Up" at the bottom of the card.
  final VoidCallback? onSignUpTap;

  @override
  State<NoorSignInScreen> createState() => _NoorSignInScreenState();
}

class _NoorSignInScreenState extends State<NoorSignInScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final AuthService _authService = AuthService();

  /// Tracks whether a Firebase sign-in request is currently in progress.
  bool isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Displays a themed SnackBar message for validation or authentication errors.
  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: const Color(0xFF7A1238),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  /// Validates credentials, calls [AuthService.signIn], and navigates to
  /// [NoorLevelMapScreen] on success.
  Future<void> _handleSubmit() async {
    if (isLoading) return;
    FocusScope.of(context).unfocus();

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (widget.onSubmit != null) {
      widget.onSubmit!(
        SignInFormData(
          email: email,
          password: password,
        ),
      );
      return;
    }

    // Validate non-empty credentials before calling Firebase.
    if (email.isEmpty) {
      _showErrorSnackBar('Please enter your email address.');
      return;
    }
    if (password.isEmpty) {
      _showErrorSnackBar('Please enter your password.');
      return;
    }

    setState(() => isLoading = true);

    try {
      await _authService.signIn(
        email: email,
        password: password,
      );

      if (!mounted) return;

      // Navigate to the Main Level Screen upon successful login.
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (_, _, _) => const NoorLevelMapScreen(),
          transitionsBuilder: (_, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } on FirebaseAuthException catch (e) {
      _showErrorSnackBar(AuthService.getErrorMessage(e));
    } catch (e) {
      _showErrorSnackBar(AuthService.getErrorMessage(e));
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _handleSignUpTap() {
    if (isLoading) return;
    if (widget.onSignUpTap != null) {
      widget.onSignUpTap!();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const NoorSignUpScreen(),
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
            const CosmicAuthBackdrop(variant: CosmicAuthVariant.signIn),
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                final isCompact = h < 760;
                final topGap = (h * 0.28).clamp(110.0, 240.0);
                final bottomGap = (h * 0.03).clamp(16.0, 28.0);
                final horizontalMargin = math.max(w * 0.068, (w - 440) * 0.5);
                final fieldGap = (h * 0.018).clamp(10.0, 16.0);
                final fieldHeight = (h * 0.062).clamp(44.0, 50.0);
                final buttonHeight = (h * 0.066).clamp(46.0, 52.0);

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
                      vertical: (h * 0.028).clamp(18.0, 28.0),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CosmicAuthHeader(
                          title: 'Welcome Back',
                          subtitle: 'Login to continue your journey',
                          compact: isCompact,
                        ),
                        SizedBox(height: fieldGap + 4),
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
                          textInputAction: TextInputAction.done,
                          height: fieldHeight,
                        ),
                        SizedBox(height: fieldGap + 6),
                        // Disable the button and show a spinner while Firebase processes.
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            IgnorePointer(
                              ignoring: isLoading,
                              child: Opacity(
                                opacity: isLoading ? 0.5 : 1.0,
                                child: CosmicGlowButton(
                                  label: 'Login',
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
                        SizedBox(height: fieldGap + 6),
                        CosmicAuthFooter(
                          prompt: "Don't have an account?",
                          actionLabel: 'Sign Up',
                          onActionTap: _handleSignUpTap,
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
